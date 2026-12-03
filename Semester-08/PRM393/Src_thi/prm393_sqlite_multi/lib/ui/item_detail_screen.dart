import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../model/field_def.dart';
import '../model/item.dart';
import '../model/table_def.dart';
import '../providers/item_notifier.dart';
import '../utils/tables.dart';
import '../utils/templates.dart';
import 'edit_item_screen.dart';
import 'ref_titles.dart';
import 'widgets/app_header.dart';
import 'widgets/state_views.dart';

/// Màn hình Detail: tiêu đề to = titleKey; bên dưới là detailLines của bảng,
/// hoặc (detailLines rỗng) MỌI field của bảng. Field khóa ngoại hiện TÊN dòng cha.
/// Dòng CHA còn có thêm danh sách các dòng CON trỏ tới nó (tắt: kShowRelatedLists = false).
/// Nút Back là mũi tên tự có ở góc trái AppBar (vì màn này được push từ danh sách).
///
/// Màn hình chỉ giữ `itemId` và tự đọc dữ liệu mới nhất từ provider,
/// nên sau khi Edit xong, thông tin ở đây tự cập nhật.
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({
    super.key,
    required this.table,
    required this.itemId,
  });

  final TableDef table;
  final int itemId;

  /// Mở màn hình chi tiết của 1 dòng
  static void open(BuildContext context, Item item) {
    final id = item.id;
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemDetailScreen(table: item.table, itemId: id),
      ),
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
    final itemsAsync = ref.watch(itemProvider(table.name));
    final item = _find(itemsAsync.value ?? const <Item>[]);

    return Scaffold(
      appBar: buildAppBar(
        table.detailTitle,
        subtitle: table.detailSubtitle,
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
          ? EmptyView(message: '${table.itemName} not found')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DetailCard(item: item),
                  if (kShowRelatedLists) _RelatedLists(parent: item),
                ],
              ),
            ),
    );
  }
}

/// Thẻ trắng hiển thị thông tin (sinh tự động từ fields của bảng)
class _DetailCard extends ConsumerWidget {
  const _DetailCard({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final table = item.table;
    final resolve = watchRefResolver(ref, table);
    final titleField = table.titleField;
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
                titleField == null
                    ? ''
                    : itemFieldText(item, titleField, resolve),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              // detailLines không rỗng: hiện đúng các dòng đã viết trong TableDef
              if (table.detailLines.isNotEmpty)
                for (final line in renderLines(
                  table.detailLines,
                  item,
                  resolve: resolve,
                ))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(line, style: textTheme.bodyLarge),
                  )
              else
                // Mặc định: hiện tất cả field của bảng
                for (final field in table.fields)
                  if (field.key != table.titleKey)
                    if (field.type == FieldType.multiline) ...[
                      const SizedBox(height: 10),
                      Text(
                        field.label,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        itemFieldText(item, field, resolve),
                        style: textTheme.bodyLarge,
                      ),
                    ] else
                      _InfoRow(
                        label: field.label,
                        value: itemFieldText(item, field, resolve),
                      ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Các dòng CON của 1 dòng cha, mỗi bảng con 1 khối: "Products (3)" + danh sách tên.
/// Bấm vào 1 dòng con để mở Detail của nó.
class _RelatedLists extends ConsumerWidget {
  const _RelatedLists({required this.parent});

  final Item parent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final sections = <Widget>[];
    for (final link in childLinksOf(parent.table)) {
      final all =
          ref.watch(itemProvider(link.table.name)).value ?? const <Item>[];
      final children = [
        for (final child in all)
          if (child.id != null && child[link.field.key] == parent.id) child,
      ];
      if (children.isEmpty) continue;
      final titleField = link.table.titleField;
      final resolveChild = watchRefResolver(ref, link.table);
      sections.add(
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Card(
            color: Colors.white,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                    child: Text(
                      '${link.table.tabLabel} (${children.length})',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  for (final child in children)
                    ListTile(
                      dense: true,
                      leading: Icon(link.table.icon, size: 20),
                      title: Text(
                        titleField == null
                            ? ''
                            : itemFieldText(child, titleField, resolveChild),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => ItemDetailScreen.open(context, child),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Column(children: sections);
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
