import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/table_def.dart';
import '../../providers/search_providers.dart';

/// Ô tìm kiếm nằm dưới banner ở trang Home.
/// Gõ chữ là danh sách lọc ngay (không cần bấm nút); nút X để xóa chữ.
///
/// Mỗi bảng có ô tìm kiếm riêng. Chữ gợi ý trong ô: searchHint của bảng (TableDef).
/// Tìm theo field nào: field có searchable: true trong TableDef (config.dart)
///   SharedPreferences: data/prefs_store.dart (hàm search)
///
/// MUỐN BỎ TÌM KIẾM: xem hướng dẫn ở ui/home_screen.dart (tìm "Ô TÌM KIẾM").
class SearchBox extends ConsumerStatefulWidget {
  const SearchBox({super.key, required this.table});

  final TableDef table;

  @override
  ConsumerState<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends ConsumerState<SearchBox> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Giữ lại chữ đã gõ nếu widget được tạo lại
    _controller = TextEditingController(
      text: ref.read(searchQueryProvider(widget.table.name)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    ref.read(searchQueryProvider(widget.table.name).notifier).set(value);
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
        hintText: widget.table.searchHint,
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
