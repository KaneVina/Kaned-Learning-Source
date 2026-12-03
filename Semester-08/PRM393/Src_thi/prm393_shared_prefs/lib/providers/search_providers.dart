import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/item.dart';
import 'item_notifier.dart';

// =====================================================================
// TÌM KIẾM - phần state (dùng chung cho SQLite và SharedPreferences)
//
//   searchQueryProvider    : chữ đang gõ trong ô tìm kiếm
//   searchResultsProvider  : danh sách ĐÃ LỌC để Home hiển thị
//                            (ô tìm kiếm trống = toàn bộ danh sách)
//
// Tìm trong các field có `searchable: true` (khai báo ở kFields, config.dart).
// Việc tìm thật sự nằm ở hàm search(keyword) của ItemNotifier.
// =====================================================================

/// Chữ đang gõ ở ô tìm kiếm
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) {
    state = value;
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Danh sách hiển thị ở Home.
/// Tự tính lại khi: (1) đổi chữ tìm kiếm, (2) thêm / sửa / xóa
/// (vì đang theo dõi itemProvider).
final searchResultsProvider = FutureProvider<List<Item>>(
  (ref) async {
    final keyword = ref.watch(searchQueryProvider).trim();
    final all = await ref.watch(itemProvider.future);
    if (keyword.isEmpty) {
      return all;
    }
    return ref.read(itemProvider.notifier).search(keyword);
  },
  // Không tự thử lại khi lỗi (Home hiện lỗi ngay + nút Retry)
  retry: (retryCount, error) => null,
);
