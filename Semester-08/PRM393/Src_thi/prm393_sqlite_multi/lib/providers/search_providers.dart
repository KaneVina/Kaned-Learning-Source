import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/field_def.dart';
import '../model/item.dart';
import '../utils/tables.dart';
import 'item_notifier.dart';

// =====================================================================
// TÌM KIẾM - phần state (dùng chung cho SQLite và SharedPreferences)
// Mỗi bảng có ô tìm kiếm riêng (truyền tên bảng vào provider):
//
//   searchQueryProvider('products')    : chữ đang gõ trong ô tìm kiếm của bảng đó
//   searchResultsProvider('products')  : danh sách ĐÃ LỌC để màn danh sách hiển thị
//                                        (ô tìm kiếm trống = toàn bộ danh sách)
//
// Tìm trong các field có `searchable: true` (khai báo trong TableDef, config.dart).
// Việc tìm thật sự nằm ở hàm search(keyword) của ItemNotifier.
// =====================================================================

/// Chữ đang gõ ở ô tìm kiếm của 1 bảng
class SearchQueryNotifier extends Notifier<String> {
  SearchQueryNotifier(this.tableName);

  final String tableName;

  @override
  String build() => '';

  void set(String value) {
    state = value;
  }
}

final searchQueryProvider =
    NotifierProvider.family<SearchQueryNotifier, String, String>(
      SearchQueryNotifier.new,
    );

/// Danh sách hiển thị của 1 bảng.
/// Tự tính lại khi: (1) đổi chữ tìm kiếm, (2) thêm / sửa / xóa
/// (vì đang theo dõi itemProvider), (3) đổi tên dòng cha (khi tìm theo khóa ngoại).
final searchResultsProvider = FutureProvider.family<List<Item>, String>(
  (ref, tableName) async {
    final keyword = ref.watch(searchQueryProvider(tableName)).trim();
    final all = await ref.watch(itemProvider(tableName).future);
    if (keyword.isEmpty) {
      return all;
    }
    // Tìm theo khóa ngoại: theo dõi cả bảng cha để kết quả cập nhật khi cha đổi tên
    for (final field in tableByName(tableName).searchableFields) {
      final parent = field.refTable;
      if (field.type == FieldType.reference && parent != null) {
        await ref.watch(itemProvider(parent).future);
      }
    }
    return ref.read(itemProvider(tableName).notifier).search(keyword);
  },
  // Không tự thử lại khi lỗi (màn hình hiện lỗi ngay + nút Retry)
  retry: (retryCount, error) => null,
);
