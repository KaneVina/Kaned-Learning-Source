import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../model/item.dart';
import '../model/table_def.dart';
import '../providers/item_notifier.dart';
import '../providers/relations.dart';
import '../providers/search_providers.dart';
import '../utils/helpers.dart';
import 'add_item_screen.dart';
import 'edit_item_screen.dart';
import 'item_detail_screen.dart';
import 'widgets/app_header.dart';
import 'widgets/banner_header.dart';
import 'widgets/item_card.dart';
import 'widgets/search_box.dart'; // <- TÌM KIẾM (muốn bỏ tìm kiếm: comment dòng này)
import 'widgets/state_views.dart';

/// Màn danh sách của MỘT bảng (1 tab): banner + ô tìm kiếm + danh sách (ListView.builder) + nút Add.
/// Mỗi dòng có nút Edit và Delete (xóa có hộp thoại xác nhận).
/// Xóa dòng cha còn dòng con: bị chặn + báo lỗi, hoặc xóa luôn con (kDeleteRule, config.dart).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.table});

  final TableDef table;

  void _openAdd(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AddItemScreen(table: table)),
    );
  }

  void _openEdit(BuildContext context, Item item) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => EditItemScreen(item: item)));
  }

  /// Hộp thoại xác nhận xóa (Task 7): Cancel / Delete
  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Item item,
  ) async {
    // Lấy trước các đối tượng cần dùng sau `await` (tránh dùng context sau async)
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(itemProvider(table.name).notifier);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(table.deleteTitle),
        content: Text(table.deleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await notifier.deleteItem(item.id!);
      showSnack(messenger, table.deletedMessage);
    } on DeleteBlockedException catch (error) {
      showSnack(messenger, error.message, isError: true);
    } catch (error) {
      showSnack(messenger, 'Failed to delete: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Danh sách hiển thị = kết quả tìm kiếm (ô tìm kiếm trống = toàn bộ danh sách)
    final itemsAsync = ref.watch(searchResultsProvider(table.name));
    final keyword = ref.watch(searchQueryProvider(table.name)).trim();

    return Scaffold(
      appBar: buildAppBar(table.homeTitle, subtitle: table.homeSubtitle),
      body: Column(
        children: [
          // Banner (đổi ảnh: xem hằng số kBannerAsset trong config.dart;
          // tab không muốn banner: showBanner: false trong TableDef)
          if (table.showBanner)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: BannerHeader(),
            ),

          // ==============================================================
          // Ô TÌM KIẾM (nằm dưới banner). Gõ chữ là danh sách lọc ngay.
          //
          // >>> MUỐN BỎ TÌM KIẾM (đề không có) - làm đúng 2 việc, mỗi việc
          //     bôi đen rồi nhấn Ctrl + /  để comment:
          //   Việc 1: ở ĐẦU FILE, dòng  import 'widgets/search_box.dart';
          //   Việc 2: 4 dòng code nằm giữa "BẮT ĐẦU Ô TÌM KIẾM" và
          //           "KẾT THÚC Ô TÌM KIẾM" bên dưới
          //           (từ dòng "Padding(" đến dòng "),")
          //   Xong. Phần còn lại (provider, hàm search ở backend) để nguyên
          //   cũng KHÔNG báo lỗi, danh sách vẫn hiện đầy đủ.
          //   (Nếu quên comment dòng import ở Việc 1: chỉ hiện cảnh báo vàng
          //    "unused import", app vẫn chạy bình thường.)
          // ==============================================================
          // >>> BẮT ĐẦU Ô TÌM KIẾM
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBox(table: table),
          ),
          // <<< KẾT THÚC Ô TÌM KIẾM
          Expanded(
            child: itemsAsync.when(
              // giữ danh sách cũ trong lúc tính kết quả mới (không nháy vòng tròn)
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ErrorView(
                message: '$error',
                onRetry: () {
                  ref.invalidate(itemProvider(table.name));
                  ref.invalidate(searchResultsProvider(table.name));
                },
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyView(
                    message: keyword.isEmpty
                        ? table.emptyText
                        : table.noResultText,
                  );
                }
                return ListView.builder(
                  // 96 = chừa chỗ dưới cùng để nút Add không che dòng cuối
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ItemCard(
                      key: ValueKey('${table.name}-${item.id}'),
                      item: item,
                      onTap: () => ItemDetailScreen.open(context, item),
                      onEdit: kShowEditButton
                          ? () => _openEdit(context, item)
                          : null,
                      onDelete: () => _confirmDelete(context, ref, item),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ===================================================================
      // NÚT ADD (góc dưới bên phải) - có 2 KIỂU, mỗi lúc chỉ dùng 1 kiểu:
      //
      //   KIỂU 1 (ĐANG DÙNG): chỉ có dấu "+", ô vuông bo góc, nền màu đậm
      //   KIỂU 2 (đang COMMENT): có chữ (addButtonLabel của bảng) bên cạnh dấu "+"
      //                          (nền màu nhạt)
      //
      // >>> MUỐN ĐỔI SANG KIỂU 2 (làm đủ 2 bước):
      //   Bước 1: XÓA toàn bộ các dòng từ  "// >>> BẮT ĐẦU KIỂU 1"
      //           đến  "// <<< KẾT THÚC KIỂU 1"  (gồm cả 2 dòng đó).
      //   Bước 2: Bôi đen đúng 5 dòng code của KIỂU 2 (từ dòng
      //           "// floatingActionButton: FloatingActionButton.extended("
      //           đến dòng "// ),") rồi nhấn Ctrl + /  để BỎ comment.
      //           Sau đó xóa luôn 2 dòng "BẮT ĐẦU/KẾT THÚC KIỂU 2".
      //   (Scaffold chỉ được có ĐÚNG 1 tham số floatingActionButton.)
      //
      // >>> MUỐN ĐỔI VỊ TRÍ NÚT (giữa / góc trái): thêm 1 dòng dưới
      //     floatingActionButton:
      //       floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      //     (hoặc .startFloat = góc dưới bên trái)
      // ===================================================================

      // >>> BẮT ĐẦU KIỂU 1: nút chỉ có dấu "+" (đang dùng)
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAdd(context),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        child: const Icon(Icons.add),
      ),
      // <<< KẾT THÚC KIỂU 1

      // >>> BẮT ĐẦU KIỂU 2: nút có chữ bên cạnh (đang comment, chữ lấy từ addButtonLabel của bảng)
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () => _openAdd(context),
      //   icon: const Icon(Icons.add),
      //   label: Text(table.addButtonLabel),
      // ),
      // <<< KẾT THÚC KIỂU 2
    );
  }
}
