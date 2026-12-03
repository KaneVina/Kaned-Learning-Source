import 'package:flutter/material.dart';

import '../../config.dart';
import '../../model/item.dart';
import '../../utils/templates.dart';

/// 1 dòng trong danh sách Home: icon | tiêu đề + dòng phụ | (sửa) | xóa
///
/// Tiêu đề = field kTitleKey, các dòng bên dưới = kCardLines (config.dart).
/// Icon bên trái: kItemIcon (config.dart).
///
/// ===== MUỐN HIỆN ẢNH thay cho icon bên trái =====
///  Thay cả khối `leading: CircleAvatar(...)` bên dưới bằng (ảnh nằm trong assets/images/):
///    leading: ClipRRect(
///      borderRadius: BorderRadius.circular(10),
///      child: Image.asset('assets/images/${item.text('image')}', width: 48, height: 48, fit: BoxFit.cover),
///    ),
///  ('image' = key của field chứa tên file ảnh)
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    this.onEdit,
  });

  final Item item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  /// null = không hiện nút sửa
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lines = renderLines(kCardLines, item);
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.only(left: 14, right: 4),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: const Icon(kItemIcon),
        ),
        title: Text(
          item.text(kTitleKey),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: lines.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in lines)
                    Text(
                      line,
                      maxLines: kCardLineMaxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit),
                onPressed: onEdit,
              ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
