import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/database_helper.dart';
import '../model/item.dart';

/// Quản lý danh sách bằng Riverpod (AsyncNotifier) + SQLite.
/// Giao diện chỉ cần:
///   ref.watch(itemProvider)                       -> `AsyncValue<List<Item>>`
///   ref.read(itemProvider.notifier).addItem(item) -> thêm / sửa / xóa
///
/// KHÔNG cần sửa file này khi đổi đề (cấu trúc bảng sinh từ kFields).
class ItemNotifier extends AsyncNotifier<List<Item>> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Chạy lần đầu khi có widget watch itemProvider: đọc dữ liệu từ SQLite
  @override
  Future<List<Item>> build() => _db.getAll();

  /// Đọc lại DB rồi cập nhật state => UI tự rebuild
  Future<void> _reload() async {
    state = AsyncValue.data(await _db.getAll());
  }

  /// TÌM KIẾM: trả về danh sách khớp từ khóa (xem db/database_helper.dart).
  /// Không đổi state của danh sách gốc (Home lấy kết quả qua searchResultsProvider).
  Future<List<Item>> search(String keyword) => _db.search(keyword);

  Future<void> addItem(Item item) async {
    await _db.insert(item);
    await _reload();
  }

  Future<void> updateItem(Item item) async {
    final changed = await _db.update(item);
    if (changed == 0) {
      throw StateError('Item ${item.id} not found');
    }
    await _reload();
  }

  Future<void> deleteItem(int id) async {
    await _db.delete(id);
    await _reload();
  }
}

final itemProvider = AsyncNotifierProvider<ItemNotifier, List<Item>>(
  ItemNotifier.new,
  // Không tự thử lại khi lỗi: màn hình hiện lỗi ngay + nút Retry (Riverpod 3
  // mặc định tự retry nhiều lần nên sẽ quay loading rất lâu).
  retry: (retryCount, error) => null,
);
