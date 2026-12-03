import '../model/table_def.dart';

// =====================================================================
// DỮ LIỆU MẪU CỦA ĐỀ (file dataSample.txt)  -  chỗ DUY NHẤT cần dán dữ liệu.
//
// Dữ liệu là 1 "object": key = tên bảng (TableDef.name, hoặc dataKey nếu có),
// value = mảng các dòng của bảng đó. Ví dụ:
//   { "categories": [ {...}, {...} ], "products": [ {...}, {...} ] }
//
// CÁCH LÀM (không cần Replace, không cần sửa gì trong JSON):
//  A. dataSample.txt của đề là 1 object chứa cả các bảng (hay gặp nhất):
//     bôi đen từ dấu { đầu tiên đến dấu } đóng cuối cùng, Ctrl + C. Ở dưới, bôi
//     đen từ { đến } nằm GIỮA 2 dòng đánh dấu (BẮT ĐẦU / KẾT THÚC VÙNG DÁN),
//     rồi Ctrl + V dán đè.
//  B. đề cho MỖI BẢNG 1 mảng riêng (mỗi mảng bắt đầu bằng [ và kết thúc bằng ]):
//     giữ nguyên cặp { } ở giữa 2 dòng đánh dấu, rồi gõ mỗi bảng 1 dòng
//     "tên_bảng": dán_mảng_vào_đây,   (nhớ dấu phẩy sau mỗi bảng)
//  KHÔNG xóa dấu chấm phẩy nằm dưới dòng KẾT THÚC.
//
// Lưu ý:
//   - Key trong JSON phải trùng `key` của field khai báo trong TableDef.
//     Key thừa bị bỏ qua. Bảng nào không có trong dữ liệu thì bắt đầu rỗng.
//   - Khóa ngoại (reference) là SỐ ID của dòng cha, vd "categoryId": 2.
//   - Chuỗi có ký tự $ phải viết thành \$ (Dart hiểu $ là nội suy).
//   - Ngày phải đúng định dạng kDateFormat trong config.dart.
//   - Đổi dữ liệu mẫu xong: tăng kDataVersion trong config.dart để app nạp lại.
// Tắt nạp dữ liệu mẫu: kSeedSampleData = false (config.dart)
// =====================================================================
const Map<String, Object?> kSampleData =
    // >>>>>>>>>> BẮT ĐẦU VÙNG DÁN (bôi đen từ { đến } rồi dán đè) >>>>>>>>>>
    {
      "categories": [
        {"id": 1, "name": "Dairy", "description": "Milk, cheese and yogurt"},
        {"id": 2, "name": "Snacks", "description": "Chips, nuts and crackers"},
        {"id": 3, "name": "Drinks", "description": "Juice, soda and water"},
        {"id": 4, "name": "Bakery", "description": "Fresh bread and pastries"},
      ],
      "products": [
        {
          "id": 1,
          "name": "Fresh Milk 1L",
          "price": 1.5,
          "quantity": 40,
          "categoryId": 1,
        },
        {
          "id": 2,
          "name": "Cheddar Cheese",
          "price": 4.25,
          "quantity": 18,
          "categoryId": 1,
        },
        {
          "id": 3,
          "name": "Potato Chips",
          "price": 2,
          "quantity": 60,
          "categoryId": 2,
        },
        {
          "id": 4,
          "name": "Roasted Almonds",
          "price": 6.75,
          "quantity": 25,
          "categoryId": 2,
        },
        {
          "id": 5,
          "name": "Orange Juice",
          "price": 3.2,
          "quantity": 35,
          "categoryId": 3,
        },
        {
          "id": 6,
          "name": "Sparkling Water",
          "price": 1.1,
          "quantity": 80,
          "categoryId": 3,
        },
        {
          "id": 7,
          "name": "Sourdough Loaf",
          "price": 5,
          "quantity": 12,
          "categoryId": 4,
        },
      ],
    }
// <<<<<<<<<< KẾT THÚC VÙNG DÁN (dấu ; ở dòng dưới phải còn nguyên) <<<<<<<<<<
;

/// Các dòng dữ liệu mẫu của 1 bảng (rỗng nếu dữ liệu mẫu không có bảng đó).
/// Tìm theo `dataKey` / `name` của bảng, không phân biệt hoa / thường.
/// KHÔNG cần sửa hàm này.
List<Map<String, Object?>> sampleRowsFor(TableDef table) {
  final wanted = table.sampleKey.toLowerCase();
  Object? raw = kSampleData[table.sampleKey];
  if (raw == null) {
    for (final entry in kSampleData.entries) {
      if (entry.key.toLowerCase() == wanted) {
        raw = entry.value;
        break;
      }
    }
  }
  if (raw is! List) return const <Map<String, Object?>>[];
  return [
    for (final row in raw)
      if (row is Map)
        {for (final entry in row.entries) '${entry.key}': entry.value},
  ];
}
