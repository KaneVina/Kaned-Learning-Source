# PRM393 Template: CRUD tự sinh theo đề (Flutter + Riverpod + SQLite (sqflite))

Template cho đề kiểu **1 bảng + danh sách / thêm / sửa / xóa / chi tiết / tìm kiếm / banner**.
**Đổi đề = dán dữ liệu + khai báo field trong `config.dart`.** Không đổi tên class, không Replace in Files, không sửa form.

## 1. Mở project và chạy

**Mở project lần đầu thấy chữ đỏ khắp nơi là CHƯA Pub get.** Làm Pub get (dòng 3 của bảng) trước, hết đỏ rồi mới chạy.

| Việc | Android Studio | VS Code |
|---|---|---|
| Mở project | **File → Open** → chọn thư mục có `pubspec.yaml` | **File → Open Folder** → chọn thư mục đó |
| Cài thư viện (1 lần) | bấm **Pub get** ở dải trên `pubspec.yaml` | **Ctrl + Shift + P** → `Flutter: Get Packages` |
| Chọn thiết bị | ô thiết bị trên thanh công cụ: chọn **Chrome** hoặc máy ảo Android (**không** chọn Windows desktop) | thanh trạng thái góc phải dưới |
| **Chạy** | **Shift + F10** (nút ▶ xanh) | **F5** |
| Dừng | **Ctrl + F2** | **Shift + F5** |
| Hot reload | **Ctrl + \\** (nút ⚡) | nút ⚡ hoặc lưu file **Ctrl + S** |
| Hot restart | **Ctrl + Shift + \\** | **Ctrl + Shift + F5** |
| Mở file theo tên | **Ctrl + Shift + N** | **Ctrl + P** |
| Tìm trong file / trong project | **Ctrl + F** / **Ctrl + Shift + F** | **Ctrl + F** / **Ctrl + Shift + F** |
| Xem lỗi (chữ đỏ) | **Alt + 6** | **Ctrl + Shift + M** |
| Sửa lỗi gợi ý | **Alt + Enter** | **Ctrl + .** |
| Comment / bỏ comment dòng | **Ctrl + /** | **Ctrl + /** |
| Format code | **Ctrl + Alt + L** | **Shift + Alt + F** |
| Terminal | **Alt + F12** | **Ctrl + `** |

Mac: Ctrl thành Cmd, Alt thành Option.
**Sửa `config.dart` hoặc `sample_data.dart` thì Stop rồi Run lại** (hot reload không đủ). Đổi ảnh banner cũng vậy.

**SQLite:** chạy được trên **Chrome** và **Android**; **Windows / Linux desktop không chạy được**. Lỗi worker / `sqlite3.wasm` trên Chrome thì chạy `dart run sqflite_common_ffi_web:setup` trong Terminal rồi Run lại (2 file `web/sqflite_sw.js`, `web/sqlite3.wasm` đã có sẵn). Dữ liệu trên Chrome lưu theo cổng `localhost:xxxxx`; muốn cố định cổng: `flutter run -d chrome --web-port 5000`.

## 2. ĐỔI SANG ĐỀ MỚI (3 bước)

### Bước 1: dán dữ liệu mẫu vào `lib/data/sample_data.dart`

1. Mở `dataSample.txt` của đề. Bấm chuột ngay **trước** dấu `[` của mảng dữ liệu, giữ **Shift** rồi bấm ngay **sau** dấu `]` đóng mảng đó. **Ctrl + C**.
2. Mở `sample_data.dart` (**Ctrl + Shift + N** hoặc **Ctrl + P**). Bôi đen từ `[` đến `]` nằm giữa 2 dòng `BẮT ĐẦU / KẾT THÚC VÙNG DÁN`, rồi **Ctrl + V** dán đè.
3. **Giữ nguyên dấu `;`** ở dòng cuối file.

Không cần sửa gì trong JSON (không regex, không đổi `{` `}`). Chuỗi có ký tự `$` thì viết `\$`.

### Bước 2: khai báo field trong `lib/config.dart` (khối `KHAI BÁO ĐỀ`)

Sửa các dòng trong khối đó theo đề:

| Dòng | Sửa thành |
|---|---|
| `kAppTitle` | tên app trong đề |
| `kItemName`, `kItemNamePlural` | `'Phone'`, `'phones'`: các chữ "Add Phone", "No phones found"... tự đổi theo |
| `kTableName` | tên bảng (`'phones'`) |
| `kFields` | **mỗi key trong JSON = 1 `FieldDef`**, theo thứ tự muốn hiện trong form |
| `kTitleKey` | key hiện làm tiêu đề dòng danh sách |
| `kCardLines` | các dòng chữ hiện dưới tiêu đề trên card, tự viết nhãn: `['Brand: {brand} - Giá: {price}', '{description}']` |
| `kDetailLines` | các dòng trên màn Detail, viết giống `kCardLines`. Để `[]` = tự hiện mọi field |
| `kItemIcon` | icon đầu dòng, ví dụ `Icons.smartphone` |
| `kDateFormat` | chỉ khi có field ngày, ví dụ `'dd/MM/yyyy'` (phải khớp ngày trong JSON) |

**Cách viết dòng (`kCardLines`, `kDetailLines`):** mỗi phần tử là **1 dòng**, gõ đúng chữ muốn thấy, `{key}` được thay bằng giá trị field đó.
- `'Brand: {brand} - Giá: {price}'` thành `Brand: Apple - Giá: 999 USD` (`suffix` / `prefix` của field tự được thêm).
- Muốn xuống dòng thì viết thêm 1 phần tử nữa, ví dụ `'{description}'`.
- Dòng mà **mọi** `{key}` đều trống thì tự bị bỏ (field không bắt buộc để trống không để lại "Note: ").
- Gõ sai key (không có trong `kFields`) thì app hiện nguyên chữ `{key}` sai đó để bạn thấy.

Cột `id` tự có, không khai báo. Key nào có trong JSON mà không khai báo thì bị bỏ qua.

**Nhìn JSON viết `FieldDef` thế nào:**

| Giá trị trong JSON | `type:` |
|---|---|
| chữ ngắn (`"Apple"`) | bỏ trống (mặc định `FieldType.text`) |
| chữ dài (mô tả) | `FieldType.multiline` |
| số nguyên (`999`) | `FieldType.integer` |
| số có phẩy (`4.5`) | `FieldType.decimal` |
| ngày (`"2026-11-06"`) | `FieldType.date` |
| `true` / `false` | `FieldType.boolean` |
| chọn 1 trong vài giá trị (`"Flagship"`) | `FieldType.dropdown` + `options: ['Flagship', 'Mid-range', 'Budget']` |

**Đề yêu cầu gì thì thêm tùy chọn đó vào `FieldDef`:**

| Đề nói | Thêm |
|---|---|
| tìm kiếm theo field này | `searchable: true` |
| không bắt buộc nhập | `required: false` |
| "must be greater than 0" | `min: 0, minExclusive: true` |
| "must be between 1 and 100" | `min: 1, max: 100` |
| chữ báo lỗi riêng | `error: 'Price must be greater than 0'` |
| hiện kèm đơn vị | `suffix: ' USD'` hoặc `prefix: '\$'` |
| chỉ cho sửa 1 field khi Edit | các field còn lại `lockOnEdit: true` |
| ngày phải từ hôm nay trở đi | `futureOnly: true` (hoặc `pastOnly: true`) |
| kiểm tra định dạng (số điện thoại, email) | `pattern: r'^\d{10}$'` + `error: '...'` |
| giá trị điền sẵn khi Add | `defaultValue: true` hoặc `'Budget'` |
| icon của ô nhập | `icon: Icons.attach_money` |

`label` là chữ trên ô nhập, ở màn Detail và trong thông báo lỗi ("Name is required").

**Ví dụ đề Phone:** bôi đen từ đầu dòng `const String kAppTitle` đến hết dòng `const IconData kItemIcon` rồi dán đè khối này (giữ nguyên `kDateFormat` bên dưới):

```dart
const String kAppTitle = 'Phone Shop Manager';
const String kItemName = 'Phone';
const String kItemNamePlural = 'phones';
const String kTableName = 'phones';
const List<FieldDef> kFields = [
  FieldDef(key: 'name', label: 'Name', icon: Icons.smartphone, searchable: true),
  FieldDef(key: 'brand', label: 'Brand', icon: Icons.business_outlined, searchable: true),
  FieldDef(
    key: 'price',
    label: 'Price (USD)',
    type: FieldType.integer,
    icon: Icons.attach_money,
    min: 0,
    minExclusive: true,
    suffix: ' USD',
  ),
  FieldDef(
    key: 'warranty',
    label: 'Warranty (months)',
    type: FieldType.integer,
    icon: Icons.verified_user_outlined,
    min: 0,
    minExclusive: true,
    suffix: ' months',
  ),
  FieldDef(
    key: 'category',
    label: 'Category',
    type: FieldType.dropdown,
    icon: Icons.category_outlined,
    options: ['Flagship', 'Mid-range', 'Budget'],
  ),
  FieldDef(key: 'description', label: 'Description', type: FieldType.multiline, icon: Icons.notes),
];
const String kTitleKey = 'name';
const List<String> kCardLines = ['Brand: {brand} - Giá: {price}', '{description}'];
const int kCardLineMaxLines = 2;
const List<String> kDetailLines = ['Brand: {brand}', 'Price: {price}', 'Warranty: {warranty}', '{description}'];
const IconData kItemIcon = Icons.smartphone;
```

Các chữ còn lại (`kBannerText`, nút, thông báo...) nằm ngay dưới khối đó, sửa nếu đề ghi khác.

### Bước 3: banner rồi chạy

1. Chép đè ảnh của đề lên `assets/images/banner.jpg` (kéo thả trong cây thư mục bên trái). Tên khác thì sửa `kBannerAsset` trong `config.dart`.
2. **Stop rồi Run.** Nếu có chữ đỏ: **Alt + 6** (Android Studio) hoặc **Ctrl + Shift + M** (VS Code), bấm dòng lỗi để nhảy tới chỗ sai.
3. Đối chiếu đề: banner, danh sách, Add, Edit, Delete (có xác nhận), Detail, tìm kiếm, thông báo lỗi.

Bảng SQLite **tự tạo từ `kFields`** (`db/database_helper.dart`, không cần sửa). Tên file database có kèm dấu vân tay của cấu trúc nên **đổi đề không cần Clear data**.

## 3. Muốn đổi gì thì sửa ở đâu

| Muốn | Sửa |
|---|---|
| Chữ nút, tiêu đề, thông báo | `config.dart` mục 2 |
| Chữ + icon trên banner | `kBannerText`, `kShowBannerText`, `kBannerIcon` |
| **Nút Add** chỉ dấu `+` ⇄ có chữ | `ui/home_screen.dart`, tìm `NÚT ADD` (làm theo chú thích ngay đó) |
| **Bỏ tìm kiếm** (đề không có) | `ui/home_screen.dart`, tìm `Ô TÌM KIẾM`: comment 2 chỗ (**Ctrl + /**) |
| Header AppBar nền xanh + chữ trắng | `kColoredAppBar = true` |
| Dòng chữ nhỏ dưới tiêu đề AppBar | `kHomeSubtitle`, `kAddSubtitle`, `kEditSubtitle`, `kDetailSubtitle` |
| Đề không có Update | `kShowEditButton = false` |
| Tắt validate | `kEnableValidation = false` |
| Bắt đầu danh sách rỗng | `kSeedSampleData = false` |
| Màu app | `kPrimaryColor`, `kBackgroundColor` |
| Chữ / dòng hiện trên card | `kCardLines` (mỗi dòng dùng `{key}`); cắt bớt khi dài: `kCardLineMaxLines` |
| Chữ / dòng hiện ở màn Detail | `kDetailLines` (để `[]` = hiện mọi field) |
| Ảnh cho từng dòng thay icon | chú thích đầu `ui/widgets/item_card.dart` |

## 4. Dùng trong project thi (tên `sp26studentcode`...)

1. `flutter create sp26studentcode`, mở project.
2. Trong `pubspec.yaml` của project mới, copy mục `dependencies:` (`flutter_riverpod`, `sqflite`, `path`, `sqflite_common_ffi_web`) và đoạn `assets:` ở cuối mục `flutter:` của template, rồi **Pub get**.
3. Xóa thư mục `lib/` của project mới, copy `lib/` của template vào. Copy luôn thư mục `assets/`.
   Copy thêm 2 file `web/sqflite_sw.js` và `web/sqlite3.wasm` vào thư mục `web/` của project mới (để chạy Chrome).
4. Xóa file `test/widget_test.dart` (file mẫu cũ của Flutter, sẽ báo lỗi).
5. Làm **mục 2** rồi chạy. Trước khi nộp: `flutter clean`.

(`import` trong `lib/` đều là đường dẫn tương đối nên tên project nào cũng chạy.)

## 5. Lỗi hay gặp

| Triệu chứng | Cách xử lý |
|---|---|
| Chữ đỏ khắp nơi khi mới mở project | Chưa Pub get: bấm **Pub get** ở dải trên `pubspec.yaml` (hoặc Terminal: `flutter pub get`) |
| Chữ đỏ ở `sample_data.dart` | Dán thiếu / thừa dấu `[` `]`, hoặc lỡ xóa dấu `;` cuối file. Dán lại theo Bước 1 |
| Lỗi ở dòng có chữ `$` trong dữ liệu | Viết `\$` thay cho `$` |
| Ô hiện `0` hoặc `-`, danh sách thiếu cột | `key` trong `FieldDef` không khớp key trong JSON (đúng chữ hoa / thường) |
| Card / Detail hiện nguyên chữ `{brand}` | `{key}` không khớp `key` nào trong `kFields` (đúng chữ hoa / thường) |
| "must be a valid date" khi sửa | `kDateFormat` không khớp định dạng ngày của đề |
| Danh sách vẫn là dữ liệu cũ sau khi đổi `sample_data.dart` | Tăng `kDataVersion` (1 thành 2) trong `config.dart`, Stop rồi Run |
| Sửa config nhưng app không đổi | Hot reload không đủ: **Stop rồi Run** |
| Banner không hiện ảnh mới | Stop + Run lại; kiểm tra tên file trong `assets/images/`; xem dòng `[Banner]` trong Debug Console |
| `Unable to load asset` | `pubspec.yaml` thiếu mục `assets:` (thụt lề 4 khoảng trắng, có dấu `/` cuối) |
| `No ProviderScope found` | Thiếu `ProviderScope` bọc `MyApp` trong `main.dart` |
| Chrome báo lỗi worker / `sqlite3.wasm` | `dart run sqflite_common_ffi_web:setup`, rồi Stop + Run |
| Chạy Windows / Linux desktop bị lỗi | sqflite không hỗ trợ desktop. Chọn Chrome hoặc Android |

## 6. Giới hạn (nói thật)

- Chưa có Login / Register / Session. Chưa có lọc theo Category, sắp xếp, hay ảnh riêng cho từng dòng (chỉ có chú thích hướng dẫn).
- Chỉ 1 bảng. Ngày lưu dạng chữ theo `kDateFormat`. Số thực hiện không có số 0 thừa (`12.0` hiện `12`). Dropdown luôn chọn sẵn phần tử đầu của `options`.
- **Đã kiểm tra:** `dart analyze` sạch và **428 kiểm tra logic mỗi bản** trên 3 đề mẫu khác dạng (Art Gallery, Phone, đề có ngày / số thực / công tắc / pattern): nạp dữ liệu mẫu từ JSON dán nguyên, thêm / sửa / xóa, id không dùng lại, mở lại app vẫn còn dữ liệu, tìm kiếm, validate, đổi `kDataVersion`. Đã thử cố ý làm hỏng code để chắc test bắt được lỗi.
- **Chưa kiểm tra:** chạy giao diện thật trên emulator / Chrome (chỗ mình làm không có Flutter engine; cách xếp các dòng trên card và Detail cũng chưa nhìn thấy thật, chỉ kiểm tra logic tạo chữ) và việc bấm nút trong IDE trên máy bạn. Lần chạy đầu bạn tự nhìn giao diện và báo mình nếu có chỗ lệch.
