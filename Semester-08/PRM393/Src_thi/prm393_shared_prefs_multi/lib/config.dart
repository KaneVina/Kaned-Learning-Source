import 'package:flutter/material.dart';

import 'model/field_def.dart';
import 'model/table_def.dart';

// =====================================================================
// FILE CẤU HÌNH  -  ĐỔI ĐỀ = sửa file này + dán dữ liệu ở data/sample_data.dart
//
//  Mục 1 (khối KHAI BÁO ĐỀ)  : danh sách BẢNG (kTables)  <<< LUÔN PHẢI SỬA
//  Mục 2 (banner)            : đổi ảnh = chép đè assets/images/banner.jpg
//  Mục 3 (công tắc + màu + thông báo xóa)
//
// Mỗi bảng = 1 TableDef = 1 tab ở thanh dưới đáy. Thêm bảng = thêm 1 TableDef.
// Quan hệ giữa bảng: field `type: FieldType.reference, refTable: 'tên bảng cha'`.
// =====================================================================

// ---------------------------------------------------------------------
// 1. KHAI BÁO ĐỀ
// ---------------------------------------------------------------------
// >>> BẮT ĐẦU KHAI BÁO ĐỀ

/// Tên ứng dụng (tiêu đề cửa sổ)
const String kAppTitle = 'Shop Manager';

/// DANH SÁCH BẢNG (mỗi TableDef = 1 tab). Bảng CHA khai báo TRƯỚC bảng con
/// cho dễ đọc (không bắt buộc).
///
/// Mỗi TableDef cần:
///   name       tên bảng (SQLite) / tiền tố key lưu (SharedPreferences)
///   itemName   tên 1 dòng ('Product'); các chữ "Add Product", "No products
///              found"... tự đổi theo. Muốn chữ khác: thêm tham số cùng tên
///              (addTitle, homeTitle, searchHint...) vào TableDef.
///   fields     mỗi key trong JSON = 1 FieldDef (xem README)
///   titleKey   key làm tiêu đề dòng (và là "tên" khi bảng khác trỏ tới)
///   cardLines  các dòng chữ dưới tiêu đề trên card: mỗi phần tử = 1 dòng,
///              {key} = giá trị field. Field khóa ngoại: {categoryId} = TÊN
///              dòng cha, {categoryId.description} = field khác của dòng cha.
///   detailLines (tùy chọn) dòng trên màn Detail, viết giống cardLines.
///              Bỏ trống = tự hiện mọi field.
///   icon       icon của tab + icon đầu card
const List<TableDef> kTables = [
  TableDef(
    name: 'categories',
    itemName: 'Category',
    icon: Icons.category_outlined,
    fields: [
      FieldDef(
        key: 'name',
        label: 'Name',
        icon: Icons.label_outline,
        searchable: true,
      ),
      FieldDef(
        key: 'description',
        label: 'Description',
        type: FieldType.multiline,
        icon: Icons.notes,
        required: false,
      ),
    ],
    titleKey: 'name',
    cardLines: ['{description}'],
  ),
  TableDef(
    name: 'products',
    itemName: 'Product',
    icon: Icons.inventory_2_outlined,
    fields: [
      FieldDef(
        key: 'name',
        label: 'Name',
        icon: Icons.shopping_bag_outlined,
        searchable: true,
      ),
      FieldDef(
        key: 'price',
        label: 'Price',
        type: FieldType.decimal,
        icon: Icons.attach_money,
        min: 0,
        minExclusive: true,
        prefix: '\$',
      ),
      FieldDef(
        key: 'quantity',
        label: 'Quantity',
        type: FieldType.integer,
        icon: Icons.numbers,
        min: 0,
      ),
      FieldDef(
        key: 'categoryId',
        label: 'Category',
        type: FieldType.reference,
        refTable: 'categories',
        icon: Icons.category_outlined,
        searchable: true,
      ),
    ],
    titleKey: 'name',
    cardLines: ['Category: {categoryId}', 'Price: {price} - Qty: {quantity}'],
  ),
];

/// Xóa 1 dòng CHA mà còn dòng CON trỏ tới nó:
///   DeleteRule.restrict = chặn + báo lỗi (kDeleteBlockedMessage)
///   DeleteRule.cascade  = xóa luôn các dòng con
const DeleteRule kDeleteRule = DeleteRule.restrict;

/// Định dạng ngày cho field kiểu date. Chỉ dùng các ký hiệu yyyy, MM, dd,
/// ví dụ 'yyyy-MM-dd' hoặc 'dd/MM/yyyy'. PHẢI KHỚP định dạng ngày trong dữ liệu mẫu (data/sample_data.dart).
const String kDateFormat = 'yyyy-MM-dd';

// <<< KẾT THÚC KHAI BÁO ĐỀ

/// Tăng số này (1 -> 2...) khi chỉ đổi DỮ LIỆU MẪU mà không đổi bảng / field,
/// để app nạp lại dữ liệu mẫu (thay cho việc Clear data).
const int kDataVersion = 1;

// ---------------------------------------------------------------------
// 2. BANNER Ở ĐẦU DANH SÁCH  (đề: "Show a header image or logo")
//    Tab nào không muốn banner: thêm `showBanner: false` vào TableDef đó.
// ---------------------------------------------------------------------

/// ĐƯỜNG DẪN ẢNH BANNER  <<<<<<<<  ĐỔI ẢNH BANNER Ở ĐÂY  >>>>>>>>
///
/// Cách nhanh nhất: chép đè file ảnh của đề lên  assets/images/banner.jpg
/// (khỏi sửa dòng này). Ảnh khác tên / khác đuôi: copy vào assets/images/
/// rồi sửa đường dẫn dưới đây cho ĐÚNG tên file (đúng chữ hoa / thường).
/// Sau đó DỪNG app rồi Run lại: hot reload KHÔNG nhận ảnh mới.
///
/// Sai tên file thì app KHÔNG crash: banner hiện nền màu thay cho ảnh và
/// cửa sổ Debug Console in dòng "[Banner] Không tìm thấy ảnh ...".
const String kBannerAsset = 'assets/images/banner.jpg';

/// Chiều cao banner (ảnh được cắt vừa khung, nên chọn ảnh dạng ngang)
const double kBannerHeight = 140;

/// true = hiện dòng chữ trên banner; false = chỉ hiện ảnh
const bool kShowBannerText = true;

/// Chữ trên banner (trong đề mẫu: "Welcome testuser123")
const String kBannerText = 'Welcome to Shop Manager';

/// Icon nhỏ cạnh chữ trên banner
const IconData kBannerIcon = Icons.storefront_outlined;

// ---------------------------------------------------------------------
// 3. CÔNG TẮC + MÀU + THÔNG BÁO
// ---------------------------------------------------------------------

/// true  = lần chạy đầu tự nạp dữ liệu mẫu (data/sample_data.dart)
/// false = bắt đầu với danh sách rỗng
const bool kSeedSampleData = true;

/// true = hiện nút bút chì (sửa) trên mỗi dòng và trong màn Detail
/// false = chỉ có xóa (đề không yêu cầu Update)
const bool kShowEditButton = true;

/// false = TẮT toàn bộ validate của form (Add + Edit)
const bool kEnableValidation = true;

/// true = màn Detail của dòng cha liệt kê luôn các dòng con
/// (vd Detail của 1 Category hiện các Product thuộc nó)
const bool kShowRelatedLists = true;

/// Thông báo khi bị chặn xóa (DeleteRule.restrict).
/// {item} = tên bảng cha (vd Category), {usedBy} = vd "3 products, 2 orders"
const String kDeleteBlockedMessage =
    'Cannot delete this {item}: it is still used by {usedBy}';

/// true = AppBar nền màu kPrimaryColor + chữ trắng (đề có header xanh đậm)
/// false = AppBar nền sáng như nền app
const bool kColoredAppBar = false;

/// Màu chủ đạo (nút, AppBar nếu kColoredAppBar = true...) và màu nền app
const Color kPrimaryColor = Color(0xFF0F766E);
const Color kBackgroundColor = Color(0xFFF1F5F9);
