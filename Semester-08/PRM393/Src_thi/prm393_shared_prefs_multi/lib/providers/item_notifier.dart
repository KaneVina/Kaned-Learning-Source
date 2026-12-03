import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../data/prefs_store.dart';
import '../model/item.dart';
import '../model/table_def.dart';
import '../utils/tables.dart';
import 'relations.dart';

/// Quản lý danh sách của MỘT bảng bằng Riverpod (AsyncNotifier) + SharedPreferences.
/// Mỗi bảng 1 notifier, phân biệt bằng tên bảng (TableDef.name):
///   ref.watch(itemProvider('products'))                      -> `AsyncValue<List<Item>>`
///   ref.read(itemProvider('products').notifier).addItem(x)   -> thêm / sửa / xóa
///
/// Xóa 1 dòng cha còn dòng con: bị chặn hoặc xóa luôn con, tùy kDeleteRule (config.dart).
///
/// KHÔNG cần sửa file này khi đổi đề.
class ItemNotifier extends AsyncNotifier<List<Item>> {
  ItemNotifier(this.tableName);

  /// TableDef.name của bảng mà notifier này quản lý
  final String tableName;

  final PrefsStore _store = PrefsStore.instance;

  TableDef get _table => tableByName(tableName);

  /// Chạy lần đầu khi có widget watch itemProvider: đọc dữ liệu của bảng
  @override
  Future<List<Item>> build() => _store.getAll(_table);

  /// Đọc lại rồi cập nhật state => UI tự rebuild
  Future<void> _reload() async {
    state = AsyncValue.data(await _store.getAll(_table));
  }

  /// TÌM KIẾM: trả về danh sách khớp từ khóa.
  /// Không đổi state của danh sách gốc (màn danh sách lấy kết quả qua searchResultsProvider).
  Future<List<Item>> search(String keyword) => _store.search(_table, keyword);

  Future<void> addItem(Item item) async {
    await _store.insert(_table, item);
    await _reload();
  }

  Future<void> updateItem(Item item) async {
    final changed = await _store.update(_table, item);
    if (changed == 0) {
      throw StateError('Item ${item.id} not found');
    }
    await _reload();
  }

  /// Xóa 1 dòng. Còn dòng con thì chặn (DeleteBlockedException) hoặc xóa luôn con.
  Future<void> deleteItem(int id) async {
    final plan = await planDelete(_store, _table, id, rule: kDeleteRule);
    await _store.deleteMany(plan.rows);
    await _reload();
    // Các bảng con bị xóa theo: nạp lại để danh sách của chúng cập nhật
    for (final other in plan.otherTables(tableName)) {
      ref.invalidate(itemProvider(other));
    }
  }
}

/// Provider theo từng bảng: itemProvider('tên bảng')
final itemProvider =
    AsyncNotifierProvider.family<ItemNotifier, List<Item>, String>(
      ItemNotifier.new,
      // Không tự thử lại khi lỗi: màn hình hiện lỗi ngay + nút Retry (Riverpod 3
      // mặc định tự retry nhiều lần nên sẽ quay loading rất lâu).
      retry: (retryCount, error) => null,
    );
