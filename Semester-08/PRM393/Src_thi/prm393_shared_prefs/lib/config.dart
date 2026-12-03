import 'package:flutter/material.dart';

import 'model/field_def.dart';

// =====================================================================
// FILE CẤU HÌNH  -  ĐỔI ĐỀ = sửa file này + dán dữ liệu ở data/sample_data.dart
//
//  Mục 1 (khối KHAI BÁO ĐỀ)  : tên bảng + danh sách field  <<< LUÔN PHẢI SỬA
//  Mục 2 (chữ hiển thị)      : tự sinh từ kItemName, chỉ sửa khi đề ghi khác
//  Mục 3 (banner)            : đổi ảnh = chép đè assets/images/banner.jpg
//  Mục 4 (công tắc + màu)
// =====================================================================

// ---------------------------------------------------------------------
// 1. KHAI BÁO ĐỀ
// ---------------------------------------------------------------------
// >>> BẮT ĐẦU KHAI BÁO ĐỀ

/// Tên ứng dụng (tiêu đề cửa sổ)
const String kAppTitle = 'Art Gallery Manager';

/// Tên 1 dòng dữ liệu (số ít) và số nhiều. Các chữ ở mục 2 lấy từ đây.
const String kItemName = 'Artwork';
const String kItemNamePlural = 'artworks';

/// Tên bảng SQLite (SharedPreferences: dùng làm tiền tố key lưu)
const String kTableName = 'artworks';

/// Danh sách field, THEO ĐÚNG THỨ TỰ hiện trong form.
/// Cột `id` tự có sẵn, KHÔNG khai báo.
/// `key` = tên key trong JSON dataSample.txt của đề (đúng chữ hoa / thường).
/// Key nào có trong JSON mà không khai báo ở đây thì bị bỏ qua.
/// Xem đầy đủ các tùy chọn (min, max, suffix, lockOnEdit...) trong README.md.
const List<FieldDef> kFields = [
  FieldDef(key: 'title', label: 'Title', icon: Icons.title, searchable: true),
  FieldDef(
    key: 'artist',
    label: 'Artist',
    icon: Icons.person_outline,
    searchable: true,
  ),
  FieldDef(
    key: 'year',
    label: 'Year',
    type: FieldType.integer,
    icon: Icons.calendar_today_outlined,
    min: 1,
    max: 9999,
  ),
  FieldDef(
    key: 'category',
    label: 'Category',
    type: FieldType.dropdown,
    icon: Icons.category_outlined,
    options: ['Abstract', 'Landscape', 'Realism'],
  ),
  FieldDef(
    key: 'description',
    label: 'Description',
    type: FieldType.multiline,
    icon: Icons.notes,
  ),
];

/// Field làm TIÊU ĐỀ của mỗi dòng trong danh sách (key)
const String kTitleKey = 'title';

/// CÁC DÒNG HIỆN DƯỚI TIÊU ĐỀ trên mỗi card ở danh sách. Mỗi phần tử = 1 dòng,
/// viết đúng chữ muốn thấy; {key} được thay bằng giá trị của field có key đó
/// (kèm prefix / suffix khai báo trong FieldDef). Ví dụ đề Phone:
///   kCardLines = [
///     'Brand: {brand} - Giá: {price}',
///     '{description}',
///   ]
/// Dòng có {key} mà giá trị trống thì tự bị bỏ. Để rỗng [] = không có dòng phụ.
const List<String> kCardLines = ['{artist} - {year}'];

/// Mỗi dòng trên card tối đa mấy dòng chữ khi quá dài (dài hơn thì cắt bằng "...")
const int kCardLineMaxLines = 2;

/// CÁC DÒNG TRÊN MÀN DETAIL (dưới tiêu đề), viết giống kCardLines.
/// Để rỗng [] = tự hiện TẤT CẢ field theo kFields, dạng "Nhãn: giá trị".
/// Ví dụ:
///   kDetailLines = [
///     'Brand: {brand}',
///     'Price: {price}',
///     '{description}',
///   ]
const List<String> kDetailLines = [];

/// Icon đầu mỗi dòng trong danh sách
const IconData kItemIcon = Icons.palette_outlined;

/// Định dạng ngày cho field kiểu date. Chỉ dùng các ký hiệu yyyy, MM, dd,
/// ví dụ 'yyyy-MM-dd' hoặc 'dd/MM/yyyy'. PHẢI KHỚP định dạng ngày trong dữ liệu mẫu (data/sample_data.dart).
const String kDateFormat = 'yyyy-MM-dd';

// <<< KẾT THÚC KHAI BÁO ĐỀ

/// Tăng số này (1 -> 2...) khi chỉ đổi DỮ LIỆU MẪU mà không đổi field,
/// để app nạp lại dữ liệu mẫu (thay cho việc Clear data).
const int kDataVersion = 1;

// ---------------------------------------------------------------------
// 2. CHỮ HIỂN THỊ (tự sinh từ kItemName; muốn khác thì gõ thẳng chữ vào)
// ---------------------------------------------------------------------
const String kHomeTitle = 'Home - $kItemName List';
const String kAddTitle = 'Add $kItemName';
const String kEditTitle = 'Edit $kItemName';
const String kDetailTitle = '$kItemName Detail';

/// Tiêu đề to bên trong thẻ form
const String kFormHeading = 'New $kItemName';
const String kEditFormHeading = 'Edit $kItemName';

/// Chữ trên các nút
const String kSaveButtonLabel = 'Save $kItemName';
const String kUpdateButtonLabel = 'Update $kItemName';

/// Chữ trên nút Add kiểu "có chữ" (chỉ dùng khi bật kiểu 2 trong home_screen.dart)
const String kAddButtonLabel = 'Add $kItemName';

/// Danh sách rỗng
const String kEmptyText = 'No $kItemNamePlural found';

/// Ô tìm kiếm (dưới banner): chữ gợi ý + thông báo khi không có kết quả
const String kSearchHint = 'Search $kItemNamePlural...';
const String kNoResultText = 'No $kItemNamePlural match your search';

/// Hộp thoại xác nhận xóa
const String kDeleteTitle = 'Delete $kItemName';
const String kDeleteMessage =
    'Are you sure you want to delete this $kItemName?';

/// SnackBar
const String kAddedMessage = '$kItemName added successfully';
const String kUpdatedMessage = '$kItemName updated successfully';
const String kDeletedMessage = '$kItemName deleted successfully';

/// Dòng chữ nhỏ dưới tiêu đề AppBar của từng màn (null = không có).
/// Ví dụ đề có header "Update Expiry" + dòng "Edit expiry date only":
///   const String? kEditSubtitle = 'Edit expiry date only';
const String? kHomeSubtitle = null;
const String? kAddSubtitle = null;
const String? kEditSubtitle = null;
const String? kDetailSubtitle = null;

// ---------------------------------------------------------------------
// 3. BANNER Ở TRANG HOME  (đề: "Show a header image or logo")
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
const String kBannerText = 'Welcome to Art Gallery';

/// Icon nhỏ cạnh chữ trên banner
const IconData kBannerIcon = Icons.museum_outlined;

// ---------------------------------------------------------------------
// 4. CÔNG TẮC + MÀU
// ---------------------------------------------------------------------

/// true  = lần chạy đầu tự nạp dữ liệu mẫu (data/sample_data.dart)
/// false = bắt đầu với danh sách rỗng
const bool kSeedSampleData = true;

/// true = hiện nút bút chì (sửa) trên mỗi dòng và trong màn Detail
/// false = chỉ có xóa (đề không yêu cầu Update)
const bool kShowEditButton = true;

/// false = TẮT toàn bộ validate của form (Add + Edit)
const bool kEnableValidation = true;

/// true = AppBar nền màu kPrimaryColor + chữ trắng (đề có header xanh đậm)
/// false = AppBar nền sáng như nền app
const bool kColoredAppBar = false;

/// Màu chủ đạo (nút, AppBar nếu kColoredAppBar = true...) và màu nền app
const Color kPrimaryColor = Color(0xFF0F766E);
const Color kBackgroundColor = Color(0xFFF1F5F9);
