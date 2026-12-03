// =====================================================================
// DỮ LIỆU MẪU CỦA ĐỀ (file dataSample.txt)  -  chỗ DUY NHẤT cần dán dữ liệu.
//
// CÁCH LÀM (3 bước, không cần Replace, không cần sửa gì trong JSON):
//   1. Mở dataSample.txt. Bôi đen MẢNG dữ liệu: từ dấu [ đầu tiên đến dấu ]
//      đóng mảng đó (lấy luôn 2 dấu ngoặc vuông), rồi Ctrl + C.
//      (JSON có nhiều mảng, ví dụ "users"? chỉ lấy mảng chứa dữ liệu của bảng.)
//   2. Ở dưới: bôi đen từ dấu [ đến dấu ] nằm GIỮA 2 dòng đánh dấu
//      (BẮT ĐẦU / KẾT THÚC VÙNG DÁN), rồi Ctrl + V dán đè.
//      KHÔNG xóa dấu chấm phẩy nằm dưới dòng KẾT THÚC.
//   3. Mở config.dart, khai báo kFields cho đúng key trong JSON.
//
// Lưu ý:
//   - Key trong JSON phải trùng `key` của field trong kFields (key thừa bị bỏ qua).
//   - Chuỗi có ký tự $ phải viết thành \$ (Dart hiểu $ là nội suy).
//   - Ngày phải đúng định dạng kDateFormat trong config.dart.
//   - Đổi dữ liệu mẫu xong: tăng kDataVersion trong config.dart (hoặc Clear data)
//     để app nạp lại.
// Tắt nạp dữ liệu mẫu: kSeedSampleData = false (config.dart)
// =====================================================================
const List<Map<String, Object?>> kSampleData =
    // >>>>>>>>>> BẮT ĐẦU VÙNG DÁN (bôi đen từ [ đến ] rồi dán đè) >>>>>>>>>>
    [
      {
        "id": 1,
        "title": "Starry Night",
        "artist": "Vincent van Gogh",
        "year": 1889,
        "category": "Abstract",
        "description":
            "A famous Abstract of a swirling night sky over a small town.",
        "createdBy": 1,
      },
      {
        "id": 2,
        "title": "Mona Lisa",
        "artist": "Leonardo da Vinci",
        "year": 1503,
        "category": "Abstract",
        "description":
            "A portrait Abstract known for the subject's mysterious smile.",
        "createdBy": 1,
      },
      {
        "id": 3,
        "title": "The Persistence of Memory",
        "artist": "Salvador Dali",
        "year": 1931,
        "category": "Abstract",
        "description": "A surreal Abstract featuring melting clocks.",
        "createdBy": 1,
      },
      {
        "id": 4,
        "title": "The Thinker",
        "artist": "Auguste Rodin",
        "year": 1902,
        "category": "Realism",
        "description":
            "A bronze Realism representing philosophy and deep thought.",
        "createdBy": 1,
      },
      {
        "id": 5,
        "title": "The Scream",
        "artist": "Edvard Munch",
        "year": 1893,
        "category": "Abstract",
        "description": "An expressionist Abstract showing anxiety and fear.",
        "createdBy": 1,
      },
      {
        "id": 6,
        "title": "Girl with a Pearl Earring",
        "artist": "Johannes Vermeer",
        "year": 1665,
        "category": "Abstract",
        "description":
            "A famous portrait sometimes called the Dutch Mona Lisa.",
        "createdBy": 2,
      },
      {
        "id": 7,
        "title": "David",
        "artist": "Michelangelo",
        "year": 1504,
        "category": "Realism",
        "description": "A marble statue representing the biblical hero David.",
        "createdBy": 2,
      },
      {
        "id": 8,
        "title": "The Kiss",
        "artist": "Gustav Klimt",
        "year": 1908,
        "category": "Abstract",
        "description": "A symbolist Abstract representing love and intimacy.",
        "createdBy": 2,
      },
      {
        "id": 9,
        "title": "Campbell's Soup Cans",
        "artist": "Andy Warhol",
        "year": 1962,
        "category": "Landscape",
        "description": "A famous Landscape work representing consumer culture.",
        "createdBy": 2,
      },
      {
        "id": 10,
        "title": "Balloon Dog",
        "artist": "Jeff Koons",
        "year": 1994,
        "category": "Realism",
        "description": "A shiny Realism resembling a balloon animal.",
        "createdBy": 2,
      },
    ]
// <<<<<<<<<< KẾT THÚC VÙNG DÁN (dấu ; ở dòng dưới phải còn nguyên) <<<<<<<<<<
;
