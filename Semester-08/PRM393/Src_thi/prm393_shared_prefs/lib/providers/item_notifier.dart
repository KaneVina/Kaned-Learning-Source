import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../data/sample_data.dart';
import '../model/field_def.dart';
import '../model/item.dart';

/// Quản lý danh sách bằng Riverpod (AsyncNotifier) + SharedPreferences.
/// Cách lưu: mỗi dòng -> 1 chuỗi JSON, cả danh sách lưu thành `List<String>`
/// dưới 1 key duy nhất (_storageKey). Id tự tăng được giữ bằng 1 bộ đếm riêng
/// (_counterKey) nên id đã xóa không bao giờ bị cấp lại (giống AUTOINCREMENT).
///
/// Key lưu có chứa schemaSignature() (xem model/item.dart): đổi đề hoặc tăng
/// kDataVersion thì app tự dùng key mới và nạp lại dữ liệu mẫu.
///
/// Giao diện chỉ cần:
///   ref.watch(itemProvider)                       -> `AsyncValue<List<Item>>`
///   ref.read(itemProvider.notifier).addItem(item) -> thêm / sửa / xóa
///
/// KHÔNG cần sửa file này khi đổi đề.
class ItemNotifier extends AsyncNotifier<List<Item>> {
  static final String _storageKey = '${kTableName}_${schemaSignature()}';
  static final String _counterKey = '${_storageKey}_last_id';

  /// Chạy lần đầu khi có widget watch itemProvider: đọc dữ liệu đã lưu
  /// (lần chạy đầu tiên: nạp dữ liệu mẫu nếu kSeedSampleData = true)
  @override
  Future<List<Item>> build() => _synchronized(_readOrSeed);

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

  /// Đọc danh sách. Chưa có key (lần chạy đầu) -> nạp dữ liệu mẫu hoặc rỗng.
  Future<List<Item>> _readOrSeed() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey);

    if (rawList == null) {
      // ===== KHỞI TẠO DỮ LIỆU MẪU (file dataSample.txt của đề) =====
      // Dữ liệu dán ở data/sample_data.dart. Lần chạy đầu tiên (chưa có key)
      // -> ghi sẵn danh sách đó xuống SharedPreferences.
      if (!kSeedSampleData) return <Item>[];
      final seeded = _withUniqueIds([
        for (final raw in kSampleData) Item.fromMap(raw),
      ]);
      var maxId = 0;
      for (final item in seeded) {
        if ((item.id ?? 0) > maxId) maxId = item.id!;
      }
      await prefs.setInt(_counterKey, maxId);
      await prefs.setStringList(_storageKey, _encode(seeded));
      return seeded;
    }

    final items = <Item>[];
    for (final raw in rawList) {
      try {
        items.add(Item.fromJson(jsonDecode(raw) as Map<String, dynamic>));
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

  /// Ghi danh sách xuống máy rồi cập nhật state => UI tự rebuild
  Future<void> _commit(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    _sortById(items);
    await prefs.setStringList(_storageKey, _encode(items));
    state = AsyncValue.data(items);
  }

  /// Thứ tự hiển thị = thứ tự thêm vào (id nhỏ lên trước), giống SQLite
  void _sortById(List<Item> items) {
    items.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
  }

  /// Cấp id mới = id lớn nhất từng cấp + 1 (tự tăng, không dùng lại id đã xóa)
  Future<int> _allocateId(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    var maxId = prefs.getInt(_counterKey) ?? 0;
    for (final item in items) {
      final id = item.id ?? 0;
      if (id > maxId) maxId = id;
    }
    final newId = maxId + 1;
    await prefs.setInt(_counterKey, newId);
    return newId;
  }

  // ----------------------------- TÌM KIẾM -----------------------------

  /// TÌM KIẾM (backend): lọc danh sách đã lưu, không phân biệt hoa/thường.
  /// Không đổi state của danh sách gốc (Home lấy kết quả qua searchResultsProvider).
  Future<List<Item>> search(String keyword) {
    final text = keyword.trim().toLowerCase();
    return _synchronized(() async {
      final items = await _readOrSeed();
      return items.where((item) => _matches(item, text)).toList();
    });
  }

  /// Khớp nếu BẤT KỲ field `searchable: true` nào chứa từ khóa.
  /// Không field nào searchable thì trả về tất cả.
  bool _matches(Item item, String text) {
    final fields = [
      for (final field in kFields)
        if (field.searchable) field,
    ];
    if (fields.isEmpty) return true;
    for (final FieldDef field in fields) {
      if (field.plainText(item[field.key]).toLowerCase().contains(text)) {
        return true;
      }
    }
    return false;
  }

  // ------------------------------- CRUD -------------------------------

  Future<void> addItem(Item item) {
    return _synchronized(() async {
      final items = await _readOrSeed();
      final id = await _allocateId(items);
      items.add(item.copyWith(id: id));
      await _commit(items);
    });
  }

  Future<void> updateItem(Item item) {
    return _synchronized(() async {
      final items = await _readOrSeed();
      final index = items.indexWhere((e) => e.id == item.id);
      if (index == -1) {
        throw StateError('Item ${item.id} not found');
      }
      items[index] = item;
      await _commit(items);
    });
  }

  Future<void> deleteItem(int id) {
    return _synchronized(() async {
      final items = await _readOrSeed();
      items.removeWhere((e) => e.id == id);
      await _commit(items);
    });
  }
}

final itemProvider = AsyncNotifierProvider<ItemNotifier, List<Item>>(
  ItemNotifier.new,
  // Không tự thử lại khi lỗi: màn hình hiện lỗi ngay + nút Retry (Riverpod 3
  // mặc định tự retry nhiều lần nên sẽ quay loading rất lâu).
  retry: (retryCount, error) => null,
);
