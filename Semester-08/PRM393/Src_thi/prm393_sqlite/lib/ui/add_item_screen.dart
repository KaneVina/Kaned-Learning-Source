import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../model/item.dart';
import '../providers/item_notifier.dart';
import '../utils/helpers.dart';
import 'widgets/app_header.dart';
import 'widgets/item_form.dart';

/// Màn hình Add. Các ô nhập sinh tự động từ kFields (widgets/item_form.dart).
/// Lưu xong: quay về Home + SnackBar (kAddedMessage).
class AddItemScreen extends ConsumerWidget {
  const AddItemScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: buildAppBar(kAddTitle, subtitle: kAddSubtitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ItemForm(
          heading: kFormHeading,
          submitLabel: kSaveButtonLabel,
          onSubmit: (Item item) async {
            // Lấy trước các đối tượng cần dùng sau `await` (tránh dùng context sau async)
            final messenger = ScaffoldMessenger.of(context);
            final navigator = Navigator.of(context);
            final notifier = ref.read(itemProvider.notifier);
            try {
              await notifier.addItem(item);
              navigator.pop();
              showSnack(messenger, kAddedMessage);
            } catch (error) {
              showSnack(messenger, 'Failed to add: $error', isError: true);
            }
          },
        ),
      ),
    );
  }
}
