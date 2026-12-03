import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../model/field_def.dart';
import '../model/item.dart';
import '../model/table_def.dart';
import '../providers/relations.dart';
import '../utils/tables.dart';
import 'sample_data.dart';

/// Lưu dữ liệu bằng SharedPreferences (singleton): PrefsStore.instance
///
/// Cách lưu: MỖI BẢNG = 1 key riêng, mỗi dòng -> 1 chuỗi JSON, cả bảng lưu
/// thành `List<String>`. Id tự tăng của mỗi bảng được giữ bằng 1 bộ đếm riêng
/// nên id đã xóa không bao giờ bị cấp lại (giống AUTOINCREMENT).
///
/// Key lưu có chứa schemaSignature() (xem model/item.dart): đổi đề hoặc tăng
/// kDataVersion thì app tự dùng key mới và nạp lại dữ liệu mẫu.
///
/// KHÔNG cần sửa file này khi đổi đề.
class PrefsStore implements RowStore {
  PrefsStore._();
  static final PrefsStore instance = PrefsStore._();

  static final String _signature = schemaSignature();

  static String _key(TableDef table) => '${table.name}_$_signature';
  static String _counterKey(TableDef table) => '${_key(table)}_last_id';

  // Hàng đợi: các thao tác chạy LẦN LƯỢT, tránh 2 thao tác cùng đọc-rồi-ghi
  // làm mất dữ liệu của nhau (vd: bấm Save 2 lần thật nhanh).
  Future<void> _queue = Future<void>.value();

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  // --------------------- Đọc / ghi SharedPreferences ---------------------

  /// Đọc 1 bảng. Chưa có key (lần chạy đầu) -> nạp dữ liệu mẫu hoặc rỗng.
  Future<List<Item>> _readOrSeed(TableDef table) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_key(table));

    if (rawList == null) {
      // ===== KHỞI TẠO DỮ LIỆU MẪU (file dataSample.txt của đề) =====
      // Dữ liệu dán ở data/sample_data.dart. Lần chạy đầu tiên (chưa có key)
      // -> ghi sẵn các dòng của bảng đó xuống SharedPreferences.
      if (!kSeedSampleData) return <Item>[];
      final seeded = _withUniqueIds([
        for (final raw in sampleRowsFor(table)) Item.fromMap(table, raw),
      ]);
      var maxId = 0;
      for (final item in seeded) {
        if ((item.id ?? 0) > maxId) maxId = item.id!;
      }
      await prefs.setInt(_counterKey(table), maxId);
      await prefs.setStringList(_key(table), _encode(seeded));
      return seeded;
    }

    final items = <Item>[];
    for (final raw in rawList) {
      try {
        items.add(
          Item.fromJson(table, jsonDecode(raw) as Map<String, dynamic>),
        );
      } catch (_) {
        // Bỏ qua bản ghi hỏng / cũ (sai format) thay vì làm app crash
      }
    }
    _sortById(items);
    return items;
  }

  /// Giữ id có sẵn trong dữ liệu mẫu; id thiếu hoặc trùng thì cấp id mới
  /// (lớn hơn mọi id đang có).
  List<Item> _withUniqueIds(List<Item> samples) {
    final used = <int>{};
    var maxId = 0;
    for (final sample in samples) {
      if ((sample.id ?? 0) > maxId) maxId = sample.id!;
    }
    final result = <Item>[];
    for (final sample in samples) {
      var id = sample.id;
      if (id == null || used.contains(id)) {
        id = ++maxId;
      }
      used.add(id);
      result.add(sample.copyWith(id: id));
    }
    return result;
  }

  List<String> _encode(List<Item> items) {
    return [for (final item in items) jsonEncode(item.toJson())];
  }

  Future<void> _write(TableDef table, List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    _sortById(items);
    await prefs.setStringList(_key(table), _encode(items));
  }

  /// Thứ tự hiển thị = thứ tự thêm vào (id nhỏ lên trước), giống SQLite
  void _sortById(List<Item> items) {
    items.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
  }

  /// Cấp id mới = id lớn nhất từng cấp + 1 (tự tăng, không dùng lại id đã xóa)
  Future<int> _allocateId(TableDef table, List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    var maxId = prefs.getInt(_counterKey(table)) ?? 0;
    for (final item in items) {
      final id = item.id ?? 0;
      if (id > maxId) maxId = id;
    }
    final newId = maxId + 1;
    await prefs.setInt(_counterKey(table), newId);
    return newId;
  }

  // ----------------------------- TÌM KIẾM -----------------------------

  /// Lấy tất cả của 1 bảng (id nhỏ lên trước)
  Future<List<Item>> getAll(TableDef table) {
    return _synchronized(() => _readOrSeed(table));
  }

  /// TÌM KIẾM (backend): lọc danh sách đã lưu, không phân biệt hoa/thường.
  /// Khớp nếu BẤT KỲ field `searchable: true` nào chứa từ khóa.
  /// Field khóa ngoại searchable: tìm theo TÊN dòng cha.
  /// Không field nào searchable thì trả về tất cả.
  Future<List<Item>> search(TableDef table, String keyword) {
    final text = keyword.trim().toLowerCase();
    return _synchronized(() async {
      final items = await _readOrSeed(table);
      final fields = table.searchableFields;
      if (fields.isEmpty) return items;

      // Với mỗi field khóa ngoại: tập id của dòng cha có tên chứa từ khóa
      final matchedParents = <String, Set<int>>{};
      for (final field in fields) {
        final refName = field.refTable;
        if (field.type != FieldType.reference || refName == null) continue;
        final parent = tableByName(refName);
        final parentField = parent.titleField;
        final parents = await _readOrSeed(parent);
        matchedParents[field.key] = {
          for (final row in parents)
            if (row.id != null &&
                parentField != null &&
                parentField
                    .plainText(row[parent.titleKey])
                    .toLowerCase()
                    .contains(text))
              row.id!,
        };
      }

      return items.where((item) {
        for (final field in fields) {
          if (field.type == FieldType.reference && field.refTable != null) {
            final id = item[field.key];
            if (id is int &&
                (matchedParents[field.key]?.contains(id) ?? false)) {
              return true;
            }
          } else if (field
              .plainText(item[field.key])
              .toLowerCase()
              .contains(text)) {
            return true;
          }
        }
        return false;
      }).toList();
    });
  }

  /// Các dòng con: dòng của [table] có field [field] == [id]
  @override
  Future<List<Item>> findByRef(TableDef table, FieldDef field, int id) {
    return _synchronized(() async {
      final items = await _readOrSeed(table);
      return items.where((item) => item[field.key] == id).toList();
    });
  }

  // ------------------------------- CRUD -------------------------------

  /// Thêm mới, trả về id vừa cấp
  Future<int> insert(TableDef table, Item item) {
    return _synchronized(() async {
      final items = await _readOrSeed(table);
      final id = await _allocateId(table, items);
      items.add(item.copyWith(id: id));
      await _write(table, items);
      return id;
    });
  }

  /// Cập nhật theo id, trả về số dòng bị ảnh hưởng (0 nếu không có id đó)
  Future<int> update(TableDef table, Item item) {
    return _synchronized(() async {
      final items = await _readOrSeed(table);
      final index = items.indexWhere((e) => e.id == item.id);
      if (index == -1) return 0;
      items[index] = item;
      await _write(table, items);
      return 1;
    });
  }

  /// Xóa nhiều dòng (có thể nhiều bảng)
  Future<void> deleteMany(List<RowRef> rows) {
    return _synchronized(() async {
      final byTable = <String, Set<int>>{};
      for (final row in rows) {
        byTable.putIfAbsent(row.table.name, () => <int>{}).add(row.id);
      }
      for (final entry in byTable.entries) {
        final table = tableByName(entry.key);
        final items = await _readOrSeed(table);
        items.removeWhere((item) => entry.value.contains(item.id));
        await _write(table, items);
      }
    });
  }
}
