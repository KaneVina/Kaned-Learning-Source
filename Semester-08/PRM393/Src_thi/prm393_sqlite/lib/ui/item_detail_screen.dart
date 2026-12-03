import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../model/field_def.dart';
import '../model/item.dart';
import '../providers/item_notifier.dart';
import '../utils/templates.dart';
import 'edit_item_screen.dart';
import 'widgets/app_header.dart';
import 'widgets/state_views.dart';

/// Màn hình Detail: tiêu đề to = kTitleKey; bên dưới là kDetailLines,
/// hoặc (kDetailLines rỗng) MỌI field trong kFields.
/// Nút Back là mũi tên tự có ở góc trái AppBar (vì màn này được push từ Home).
///
/// Màn hình chỉ giữ `itemId` và tự đọc dữ liệu mới nhất từ provider,
/// nên sau khi Edit xong, thông tin ở đây tự cập nhật.
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final int itemId;

  /// Mở màn hình chi tiết của 1 dòng
  static void open(BuildContext context, Item item) {
    final id = item.id;
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(itemId: id)),
    );
  }

  Item? _find(List<Item> items) {
    for (final item in items) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(itemProvider);
    final item = _find(itemsAsync.value ?? const <Item>[]);

    return Scaffold(
      appBar: buildAppBar(
        kDetailTitle,
        subtitle: kDetailSubtitle,
        actions: [
          if (item != null && kShowEditButton)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EditItemScreen(item: item),
                  ),
                );
              },
            ),
        ],
      ),
      body: item == null
          ? const EmptyView(message: '$kItemName not found')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _DetailCard(item: item),
            ),
    );
  }
}

/// Thẻ trắng hiển thị thông tin (sinh tự động từ kFields)
class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.text(kTitleKey),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              // kDetailLines không rỗng: hiện đúng các dòng đã viết trong config.dart
              if (kDetailLines.isNotEmpty)
                for (final line in renderLines(kDetailLines, item))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(line, style: textTheme.bodyLarge),
                  )
              else
                // Mặc định: hiện tất cả field theo kFields
                for (final field in kFields)
                  if (field.key != kTitleKey)
                    if (field.type == FieldType.multiline) ...[
                      const SizedBox(height: 10),
                      Text(
                        field.label,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(item.text(field.key), style: textTheme.bodyLarge),
                    ] else
                      _InfoRow(label: field.label, value: item.text(field.key)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 1 dòng "Nhãn:  Giá trị"
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text('$label:', style: textTheme.bodyLarge),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
