import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../model/item.dart';
import '../providers/item_notifier.dart';
import '../utils/helpers.dart';
import 'widgets/app_header.dart';
import 'widgets/item_form.dart';

/// Màn hình Edit: dùng lại đúng form của màn Add, đã điền sẵn dữ liệu cũ.
/// Field khai báo `lockOnEdit: true` hiện nhưng bị khóa.
/// Mở từ nút bút chì ở Home hoặc ở màn Detail.
class EditItemScreen extends ConsumerWidget {
  const EditItemScreen({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: buildAppBar(kEditTitle, subtitle: kEditSubtitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ItemForm(
          heading: kEditFormHeading,
          submitLabel: kUpdateButtonLabel,
          initial: item,
          onSubmit: (Item updated) async {
            final messenger = ScaffoldMessenger.of(context);
            final navigator = Navigator.of(context);
            final notifier = ref.read(itemProvider.notifier);
            try {
              await notifier.updateItem(updated);
              navigator.pop();
              showSnack(messenger, kUpdatedMessage);
            } catch (error) {
              showSnack(messenger, 'Failed to update: $error', isError: true);
            }
          },
        ),
      ),
    );
  }
}
