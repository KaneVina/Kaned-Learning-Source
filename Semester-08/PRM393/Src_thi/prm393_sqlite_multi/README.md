# PRM393 Template NHIỀU BẢNG (Flutter + Riverpod + SQLite (sqflite))

Template cho đề có **từ 2 bảng trở lên** (có quan hệ hoặc không). Mỗi bảng là **1 tab ở thanh dưới đáy**, mỗi bảng có danh sách / thêm / sửa / xóa / chi tiết / tìm kiếm.
**Đổi đề = dán dữ liệu + khai báo bảng trong `config.dart`.** Không đổi tên class, không Replace in Files, không sửa form.

## 1. Mở project và chạy

**Mở project lần đầu thấy chữ đỏ khắp nơi là CHƯA Pub get.** Làm Pub get (dòng 3 của bảng) trước, hết đỏ rồi mới chạy.

| Việc | Android Studio | VS Code |
|---|---|---|
| Mở project | **File → Open** → chọn thư mục **có `pubspec.yaml` ngay bên trong** | **File → Open Folder** → chọn thư mục đó |
| Cài thư viện (1 lần) | bấm **Pub get** ở dải trên `pubspec.yaml` | **Ctrl + Shift + P** → `Flutter: Get Packages` |
| Chọn thiết bị | ô thiết bị trên thanh công cụ (Chrome hoặc máy ảo) | thanh trạng thái góc phải dưới |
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
**Sửa `config.dart` hoặc `sample_data.dart` thì Stop rồi Run lại** (hot reload không đủ, và có thể báo lỗi lạ). Đổi ảnh banner cũng vậy.
Windows: Pub get báo "Developer Mode" thì bấm **Win + R**, gõ `ms-settings:developers`, bật **Developer Mode**, rồi Pub get lại.

**SQLite:** chạy được trên **Chrome** và **Android**; **Windows / Linux desktop không chạy được**. Lỗi worker / `sqlite3.wasm` trên Chrome thì chạy `dart run sqflite_common_ffi_web:setup` trong Terminal rồi Run lại (2 file `web/sqflite_sw.js`, `web/sqlite3.wasm` đã có sẵn). Dữ liệu trên Chrome lưu theo cổng `localhost:xxxxx`; muốn cố định cổng: `flutter run -d chrome --web-port 5000`.

## 2. ĐỔI SANG ĐỀ MỚI (3 bước)

### Bước 1: dán dữ liệu mẫu vào `lib/data/sample_data.dart`

Dữ liệu là 1 object: **tên bảng → mảng các dòng**, ví dụ `{ "categories": [...], "products": [...] }`.

1. Mở `dataSample.txt` của đề. Nếu file là 1 object chứa các bảng: bấm ngay **trước** dấu `{` đầu tiên, giữ **Shift** rồi bấm ngay **sau** dấu `}` đóng cuối cùng. **Ctrl + C**.
2. Mở `sample_data.dart`. Bôi đen từ `{` đến `}` nằm giữa 2 dòng `BẮT ĐẦU / KẾT THÚC VÙNG DÁN`, rồi **Ctrl + V** dán đè.
3. **Giữ nguyên dấu `;`** ở dòng dưới.

Đề cho **mỗi bảng 1 mảng `[...]` riêng**: giữ cặp `{ }` đang có, gõ mỗi bảng 1 dòng `"tên_bảng": ` rồi dán mảng, cuối dòng có dấu `,`.
Tên bảng trong dữ liệu phải trùng `name` của bảng trong `config.dart` (không phân biệt hoa / thường). Khác hẳn thì thêm `dataKey: '...'` vào `TableDef`.
Key thừa, bảng thừa trong JSON bị bỏ qua. Bảng không có trong JSON thì bắt đầu rỗng. Khóa ngoại trong JSON là **số id** của dòng cha. Chuỗi có ký tự `$` thì viết `\$`.

### Bước 2: khai báo bảng trong `lib/config.dart` (khối `KHAI BÁO ĐỀ`)

Trong khối đó: `kAppTitle` (tên app), **`kTables`** (mỗi bảng 1 `TableDef`), `kDeleteRule` (xem dưới), `kDateFormat` (chỉ khi có ngày, vd `'dd/MM/yyyy'`, phải khớp ngày trong JSON). Thêm bảng = thêm 1 `TableDef`; thứ tự trong `kTables` = thứ tự tab.

| Trong `TableDef` | Điền |
|---|---|
| `name` | tên bảng, vd `'products'` |
| `itemName` | tên 1 dòng, vd `'Product'`: các chữ "Add Product", "No products found"... tự đổi theo |
| `fields` | **mỗi key trong JSON của bảng = 1 `FieldDef`**, theo thứ tự muốn hiện trong form |
| `titleKey` | key làm tiêu đề dòng (và là "tên" khi bảng khác trỏ tới) |
| `cardLines` | các dòng dưới tiêu đề trên card, mỗi phần tử 1 dòng: `['Category: {categoryId}', 'Price: {price}']` |
| `detailLines` | (tùy chọn) các dòng trên màn Detail, viết giống `cardLines`. Bỏ trống = hiện mọi field |
| `icon` | icon của tab và card, vd `Icons.inventory_2_outlined` |

Cột `id` tự có, không khai báo. `{key}` trong `cardLines` / `detailLines` được thay bằng giá trị field (kèm `prefix` / `suffix`). Dòng mà mọi `{key}` đều trống thì tự bị bỏ; gõ sai key thì hiện nguyên `{key}` để bạn thấy.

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
| **số id của dòng ở bảng khác** (`"categoryId": 2`) | **`FieldType.reference` + `refTable: 'categories'`** (tên bảng cha) |

**Quan hệ giữa bảng:** ở bảng CON thêm field
```dart
FieldDef(key: 'categoryId', label: 'Category', type: FieldType.reference, refTable: 'categories', searchable: true),
```
- Form hiện **dropdown chọn dòng cha**. Card và Detail hiện **tên** dòng cha (field `titleKey` của bảng cha), không hiện số id.
- `{categoryId}` = tên cha; `{categoryId.description}` = field khác của cha (chỉ 1 cấp).
- Màn Detail của dòng cha tự **liệt kê các dòng con** (bấm để mở).
- `searchable: true` trên field khóa ngoại: ô tìm kiếm tìm theo **tên cha**.
- **Nhiều-nhiều** (Student - Course): làm 1 bảng trung gian (Enrollment) có 2 field `reference`.
- **Bảng trỏ tới chính nó** (danh mục cha - con): `refTable` là `name` của chính bảng đó, thêm `required: false`.

**Xóa dòng cha khi còn dòng con** (`kDeleteRule`):
- `DeleteRule.restrict` (mặc định): chặn, hiện "Cannot delete this Category: it is still used by 2 products". Chữ này sửa ở `kDeleteBlockedMessage`.
- `DeleteRule.cascade`: xóa luôn dòng con, cháu...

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

**Ví dụ 3 bảng** (Student, Course, và bảng trung gian Enrollment): bôi đen **mọi thứ nằm giữa** 2 dòng `// >>> BẮT ĐẦU KHAI BÁO ĐỀ` và `// <<< KẾT THÚC KHAI BÁO ĐỀ` (giữ lại 2 dòng đó), rồi dán đè khối này:

```dart
const String kAppTitle = 'School Manager';

const List<TableDef> kTables = [
  TableDef(
    name: 'students',
    itemName: 'Student',
    icon: Icons.person_outline,
    fields: [
      FieldDef(key: 'fullName', label: 'Full name', searchable: true),
      FieldDef(key: 'email', label: 'Email', searchable: true),
    ],
    titleKey: 'fullName',
    cardLines: ['{email}'],
  ),
  TableDef(
    name: 'courses',
    itemName: 'Course',
    icon: Icons.menu_book_outlined,
    fields: [
      FieldDef(key: 'title', label: 'Title', searchable: true),
      FieldDef(
        key: 'credits',
        label: 'Credits',
        type: FieldType.integer,
        min: 1,
        suffix: ' credits',
      ),
    ],
    titleKey: 'title',
    cardLines: ['{credits}'],
  ),
  TableDef(
    name: 'enrollments',
    itemName: 'Enrollment',
    icon: Icons.assignment_outlined,
    fields: [
      FieldDef(
        key: 'studentId',
        label: 'Student',
        type: FieldType.reference,
        refTable: 'students',
        searchable: true,
      ),
      FieldDef(
        key: 'courseId',
        label: 'Course',
        type: FieldType.reference,
        refTable: 'courses',
        searchable: true,
      ),
      FieldDef(
        key: 'grade',
        label: 'Grade',
        type: FieldType.decimal,
        required: false,
      ),
    ],
    titleKey: 'studentId',
    cardLines: ['Course: {courseId}', 'Grade: {grade}'],
  ),
];

const DeleteRule kDeleteRule = DeleteRule.restrict;
const String kDateFormat = 'yyyy-MM-dd';
```

Dữ liệu mẫu tương ứng (dán ở Bước 1):

```json
{
  "students": [{"id": 1, "fullName": "An", "email": "an@school.edu"}],
  "courses": [{"id": 1, "title": "Mobile Programming", "credits": 3}],
  "enrollments": [{"id": 1, "studentId": 1, "courseId": 1, "grade": 8.5}]
}
```

### Bước 3: banner rồi chạy

1. Chép đè ảnh của đề lên `assets/images/banner.jpg` (kéo thả trong cây thư mục bên trái). Tên khác thì sửa `kBannerAsset` trong `config.dart`.
2. **Stop rồi Run.** Nếu app mở ra màn **"Lỗi cấu hình"**: đọc từng dòng lỗi, sửa trong `config.dart`. Nếu có chữ đỏ trong code: **Alt + 6** (Android Studio) hoặc **Ctrl + Shift + M** (VS Code), bấm dòng lỗi để nhảy tới chỗ sai.
3. Đối chiếu đề: banner, từng tab, Add (dropdown chọn dòng cha), Edit, Delete (có xác nhận, thử xóa dòng cha còn con), Detail, tìm kiếm, thông báo lỗi.

Dữ liệu lưu bằng SQLite, mỗi bảng 1 bảng SQL (`db/database_helper.dart`, không cần sửa). Tên file database kèm dấu vân tay của cấu trúc nên **đổi đề không cần Clear data**.

## 3. Muốn đổi gì thì sửa ở đâu

| Muốn | Sửa |
|---|---|
| Chữ nút, tiêu đề, thông báo của 1 bảng | thêm tham số cùng tên vào `TableDef` của bảng đó: `homeTitle`, `addTitle`, `editTitle`, `detailTitle`, `formHeading`, `saveButtonLabel`, `updateButtonLabel`, `emptyText`, `searchHint`, `deleteMessage`, `addedMessage`... |
| Tên tab | `tabLabel: '...'` trong `TableDef` |
| Số nhiều tự sinh sai (vd Person) | `itemNamePlural: 'people'` trong `TableDef` |
| Dòng chữ nhỏ dưới tiêu đề AppBar | `homeSubtitle`, `addSubtitle`, `editSubtitle`, `detailSubtitle` trong `TableDef` |
| Tab không có banner | `showBanner: false` trong `TableDef` |
| Chữ + icon trên banner | `kBannerText`, `kShowBannerText`, `kBannerIcon` |
| **Nút Add** chỉ dấu `+` ⇄ có chữ | `ui/home_screen.dart`, tìm `NÚT ADD` (làm theo chú thích ngay đó) |
| **Bỏ tìm kiếm** (đề không có) | `ui/home_screen.dart`, tìm `Ô TÌM KIẾM`, làm theo chú thích ngay đó (comment dòng `import` ở đầu file và 4 dòng `Padding(...)`, bằng **Ctrl + /**) |
| Header AppBar nền xanh + chữ trắng | `kColoredAppBar = true` |
| Đề không có Update | `kShowEditButton = false` |
| Tắt validate | `kEnableValidation = false` |
| Detail của dòng cha không liệt kê dòng con | `kShowRelatedLists = false` |
| Bắt đầu danh sách rỗng | `kSeedSampleData = false` |
| Màu app | `kPrimaryColor`, `kBackgroundColor` |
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
| Chữ đỏ khắp nơi khi mới mở project | Chưa Pub get: bấm **Pub get** ở dải trên `pubspec.yaml` (hoặc Terminal: `flutter pub get`). Nút ▶ xám: bạn đang mở nhầm thư mục ngoài, mở thư mục có `pubspec.yaml` |
| App mở ra màn "Lỗi cấu hình" | Đọc từng dòng lỗi (thiếu bảng cha, `titleKey` sai, trùng tên bảng / field...), sửa trong `config.dart`, Stop + Run |
| Chữ đỏ ở `sample_data.dart` | Dán thiếu / thừa dấu `{` `}` hoặc `[` `]`, hoặc lỡ xóa dấu `;` cuối. Dán lại theo Bước 1 |
| Lỗi ở dòng có chữ `$` trong dữ liệu | Viết `\$` thay cho `$` |
| 1 tab trống dù đề có dữ liệu | Tên bảng trong dữ liệu mẫu không khớp `name` của `TableDef` (thêm `dataKey: '...'`) |
| Ô hiện `0` hoặc `-`, danh sách thiếu cột | `key` trong `FieldDef` không khớp key trong JSON (đúng chữ hoa / thường) |
| Card / Detail hiện nguyên chữ `{brand}` | `{key}` không khớp `key` nào của bảng đó |
| Dropdown cha báo "No ... yet - add one first" | Bảng cha chưa có dòng nào: sang tab bảng cha thêm trước |
| Xóa dòng cha bị báo "Cannot delete..." | Đúng ý đồ của `DeleteRule.restrict`. Muốn xóa luôn con: `kDeleteRule = DeleteRule.cascade` |
| "must be a valid date" khi sửa | `kDateFormat` không khớp định dạng ngày của đề |
| Danh sách vẫn là dữ liệu cũ sau khi đổi `sample_data.dart` | Tăng `kDataVersion` (1 thành 2) trong `config.dart`, Stop rồi Run |
| Sửa config nhưng app không đổi / báo lỗi lạ | Hot reload không đủ: **Stop rồi Run** |
| Banner không hiện ảnh mới | Stop + Run lại; kiểm tra tên file trong `assets/images/`; xem dòng `[Banner]` trong Debug Console |
| `Unable to load asset` | `pubspec.yaml` thiếu mục `assets:` (thụt lề 4 khoảng trắng, có dấu `/` cuối) |
| `No ProviderScope found` | Thiếu `ProviderScope` bọc `MyApp` trong `main.dart` |
| Pub get báo "Developer Mode" (Windows) | **Win + R**, gõ `ms-settings:developers`, bật Developer Mode, Pub get lại |
| Chrome báo lỗi worker / `sqlite3.wasm` | `dart run sqflite_common_ffi_web:setup`, rồi Stop + Run |
| Chạy Windows / Linux desktop bị lỗi | sqflite không hỗ trợ desktop. Chọn Chrome hoặc Android |

## 6. Giới hạn (nói thật)

- Chưa có Login / Register / Session. Chưa có lọc theo Category, sắp xếp, hay ảnh riêng cho từng dòng (chỉ có chú thích hướng dẫn).
- Mỗi bảng là 1 mảng phẳng. **Khóa ngoại phải là số id**: id dạng chữ (`"P001"`) và dữ liệu lồng nhau (1 đơn hàng chứa mảng sản phẩm) chưa hỗ trợ.
- `{categoryId.description}` chỉ lấy 1 cấp: nếu field đó của cha lại là khóa ngoại thì hiện số id.
- Thanh tab dưới đáy chật khi hơn 5 bảng. Ngày lưu dạng chữ theo `kDateFormat`. Số thực hiện không có số 0 thừa (`12.0` hiện `12`). Dropdown luôn chọn sẵn phần tử đầu của `options`.
- **Đã kiểm tra:** `dart analyze` sạch và **1492 kiểm tra logic mỗi bản** trên 8 đề mẫu khác dạng (1 bảng; 2 bảng khóa ngoại; 3 bảng nhiều-nhiều; chuỗi 4 bảng xóa dây chuyền; bảng cha - con trong cùng 1 bảng có cả vòng lặp; 3 bảng độc lập, 1 bảng không có dữ liệu; chặn xóa và xóa dây chuyền): nạp dữ liệu mẫu từ JSON dán nguyên (dữ liệu rác, id dạng chữ, khóa ngoại mồ côi), thêm / sửa / xóa từng bảng, id không dùng lại, mở lại app vẫn còn dữ liệu, tìm kiếm (kể cả theo tên cha), validate, chặn xóa / xóa dây chuyền đúng tập dòng, đổi `kDataVersion`, và 4 kiểu cấu hình sai được báo đúng lỗi. Đã thử cố ý làm hỏng code 12 kiểu để chắc test bắt được lỗi.
- **Chưa kiểm tra:** chạy giao diện thật trên emulator / Chrome (chỗ mình làm không có Flutter engine): thanh tab, dropdown khóa ngoại, màn Detail liệt kê dòng con, thông báo chặn xóa mới chỉ qua bước biên dịch và đọc lại code. Việc bấm nút trong IDE trên máy bạn cũng chưa thử. Lần chạy đầu bạn tự nhìn giao diện và báo mình nếu có chỗ lệch.
