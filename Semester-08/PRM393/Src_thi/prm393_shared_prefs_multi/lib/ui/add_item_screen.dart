import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/item.dart';
import '../model/table_def.dart';
import '../providers/item_notifier.dart';
import '../utils/helpers.dart';
import 'widgets/app_header.dart';
import 'widgets/item_form.dart';

/// Màn hình Add của 1 bảng. Các ô nhập sinh tự động từ fields của bảng (widgets/item_form.dart).
/// Lưu xong: quay về danh sách + SnackBar (addedMessage của bảng).
class AddItemScreen extends ConsumerWidget {
  const AddItemScreen({super.key, required this.table});

  final TableDef table;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: buildAppBar(table.addTitle, subtitle: table.addSubtitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ItemForm(
          table: table,
          heading: table.formHeading,
          submitLabel: table.saveButtonLabel,
          onSubmit: (Item item) async {
            // Lấy trước các đối tượng cần dùng sau `await` (tránh dùng context sau async)
            final messenger = ScaffoldMessenger.of(context);
            final navigator = Navigator.of(context);
            final notifier = ref.read(itemProvider(table.name).notifier);
            try {
              await notifier.addItem(item);
              navigator.pop();
              showSnack(messenger, table.addedMessage);
            } catch (error) {
              showSnack(messenger, 'Failed to add: $error', isError: true);
            }
          },
        ),
      ),
    );
  }
}
