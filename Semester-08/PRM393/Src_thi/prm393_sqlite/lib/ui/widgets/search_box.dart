import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config.dart';
import '../../providers/search_providers.dart';

/// Ô tìm kiếm nằm dưới banner ở trang Home.
/// Gõ chữ là danh sách lọc ngay (không cần bấm nút); nút X để xóa chữ.
///
/// Chữ gợi ý trong ô: kSearchHint (config.dart).
/// Tìm theo field nào: field có searchable: true trong kFields (config.dart)
///   - SQLite:            db/database_helper.dart  (hàm search)
///   - SharedPreferences: providers/item_notifier.dart (hàm _matches)
///
/// MUỐN BỎ TÌM KIẾM: xem hướng dẫn ở ui/home_screen.dart (tìm "Ô TÌM KIẾM").
class SearchBox extends ConsumerStatefulWidget {
  const SearchBox({super.key});

  @override
  ConsumerState<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends ConsumerState<SearchBox> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Giữ lại chữ đã gõ nếu widget được tạo lại
    _controller = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    ref.read(searchQueryProvider.notifier).set(value);
    setState(() {}); // cập nhật nút X
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: kSearchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.close),
                onPressed: _clear,
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
