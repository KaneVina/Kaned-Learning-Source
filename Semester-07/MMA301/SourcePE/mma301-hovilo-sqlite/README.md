# Hướng dẫn tạo và chỉnh sửa dự án Expo (React Native)

## 📑 Mục lục

1. [Khởi tạo dự án](#1-khởi-tạo-dự-án)
2. [Trang Home](#2-trang-home)
3. [Trang Add (Thêm mới)](#3-trang-add-thêm-mới)
4. [Trang Detail (Chi tiết)](#4-trang-detail-chi-tiết)
5. [SQLite](#5-sqlite)
6. [Bảng mã màu cơ bản](#6-bảng-mã-màu-cơ-bản)
7. [Render Icon (Expo Vector Icons)](#7-render-icon-expo-vector-icons)

---

## 1. Khởi tạo dự án

| Bước | Nội dung |
|------|----------|
| 1 | Mở thư mục làm việc trong ổ **D** → mở **CMD** tại đó |
| 2 | Chạy lệnh: `npx create-expo-app@latest --template blank` |
| 3 | Khi được hỏi **"What is your app named?"** → đặt tên app theo đúng yêu cầu đề bài |
| 4 | Chọn phiên bản **SDK** phù hợp rồi để công cụ tạo dự án |
| 5 | Sau khi có dự án, mở file **`package.json`** của **template mẫu**, copy phần `dependencies`, dán đè vào `package.json` của dự án vừa tạo |
| 6 | Chạy lệnh cài đặt thư viện: `npm i` |
| 7 | Copy thư mục **source code** (nếu có sẵn) vào dự án |
| 8 | Chạy lệnh: `npx expo start --tunnel` |

---

## 2. Trang Home

- Thêm các **Text** hiển thị thông tin cần thiết
- Nhập **field** (trường dữ liệu) tương ứng vào giao diện

---

## 3. Trang Add (Thêm mới)

- Sửa **biến state** `formData` cho phù hợp với các trường dữ liệu của đề bài
- Sửa lại **UI các ô input** tương ứng với `formData`
- Trong file **`itemUtils`**, tại hàm **`addItem`**, sửa lại **giá trị mặc định** của biến `visited`

---

## 4. Trang Detail (Chi tiết)

Có **3 loại field** cần xử lý khi copy giao diện:

| Loại | Đặc điểm |
|------|----------|cV
| **id** | Không cho phép sửa (read-only) |
| **input (text)** | Cho phép sửa, dữ liệu dạng chuỗi |
| **input (số)** | Cho phép sửa, dữ liệu dạng số |

### a. Đối với field loại input (text)
Cần sửa các phần sau cho khớp với field mới:
- `label`
- `TextInput.value`
- `TextInput.onChangeText`
- `TextInput.placeholder`
- Tên biến lưu **trạng thái không chỉnh sửa được** (giá trị gốc để so sánh khi hủy sửa)

### b. Đối với field loại input (số)
- Làm tương tự như input text
- **Lưu ý:** phải convert qua lại giữa **string** (giá trị hiển thị trên `TextInput`) và **number** (giá trị lưu trong state/DB)

### c. Xử lý logic
- Sửa lại **biến `formData`** cho đúng với các field của trang Detail
- **Tắt phần validate** (kiểm tra hợp lệ) trong hàm **`handleUpdate`**

---

## 5. SQLite

- Sửa lại **câu query** (SELECT / INSERT / UPDATE) cho khớp với cấu trúc bảng và các field mới của đề bài

### Các kiểu dữ liệu (data type) thường dùng trong SQLite

| Kiểu | Ý nghĩa | Ví dụ |
|------|---------|-------|
| `TEXT` | Chuỗi ký tự (string) | tên, địa chỉ, loại, id (dạng uuid) |
| `INTEGER` | Số nguyên | số lượng, trạng thái true/false (0/1), timestamp |
| `REAL` | Số thực (có phần thập phân) | rating (4.5), giá tiền (12.99) |
| `BLOB` | Dữ liệu nhị phân thô | ảnh, file (ít dùng trong bài tập cơ bản) |

> 💡 SQLite **không có kiểu `BOOLEAN`** — nên `visited` (true/false) phải lưu dưới dạng `INTEGER` với giá trị `0` (false) hoặc `1` (true)

### Các ràng buộc (constraint) thường dùng

| Ràng buộc | Ý nghĩa |
|-----------|---------|
| `PRIMARY KEY` | Khóa chính — giá trị **duy nhất**, dùng để định danh từng dòng (row), không được trùng |
| `NOT NULL` | **Bắt buộc phải có giá trị**, không được để trống (null) khi insert |
| `DEFAULT <giá_trị>` | Nếu không truyền giá trị khi insert, cột sẽ **tự động lấy giá trị mặc định** này |
| `UNIQUE` | Giá trị trong cột không được trùng nhau giữa các dòng (khác `PRIMARY KEY` ở chỗ 1 bảng có thể có nhiều cột `UNIQUE`) |
| `AUTOINCREMENT` | Tự động tăng dần giá trị (thường dùng với `INTEGER PRIMARY KEY`) |

### Giải thích ví dụ câu lệnh tạo bảng

```sql
CREATE TABLE IF NOT EXISTS items (
  id TEXT PRIMARY KEY NOT NULL,     -- id kiểu chuỗi, là khóa chính, bắt buộc có
  name TEXT NOT NULL,               -- tên, kiểu chuỗi, bắt buộc nhập
  location TEXT NOT NULL,           -- địa chỉ, kiểu chuỗi, bắt buộc nhập
  type TEXT NOT NULL,               -- loại, kiểu chuỗi, bắt buộc nhập
  rating REAL NOT NULL,             -- điểm đánh giá, số thực (vd 4.5), bắt buộc nhập
  visited INTEGER DEFAULT 0,        -- trạng thái ghé thăm, số nguyên, mặc định = 0 (chưa ghé)
  created_at INTEGER NOT NULL       -- thời gian tạo (timestamp), số nguyên, bắt buộc có
);
```

- `IF NOT EXISTS`: chỉ tạo bảng nếu **chưa tồn tại**, tránh lỗi khi chạy lại nhiều lần
- `visited INTEGER DEFAULT 0`: khi thêm item mới mà **không truyền** giá trị `visited`, SQLite tự gán `0` (nghĩa là "chưa ghé thăm")
- `created_at INTEGER`: thường lưu dạng **Unix timestamp** (số mili-giây), lấy bằng `Date.now()` trong JavaScript

---

## 6. Bảng mã màu cơ bản

| Màu | Mã hex | Xem trước |
|-----|--------|-----------|
| Đỏ | `#FF4444` | 🟥 |
| Cam | `#FF8800` | 🟧 |
| Vàng | `#FFBB33` | 🟨 |
| Xanh lá | `#00C851` | 🟩 |
| Xanh dương | `#33B5E5` | 🟦 |
| Tím | `#AA66CC` | 🟪 |
| Đen | `#000000` | ⬛ |
| Trắng | `#FFFFFF` | ⬜ |
| Xám | `#9E9E9E` | ⬜ |
| Xanh navy | `#2BBBAD` | 🟦 |

---

## 7. Render Icon (Expo Vector Icons)

Cài đặt (nếu chưa có sẵn trong dependencies):
```
npx expo install @expo/vector-icons
```

### Import
```jsx
import { Ionicons, MaterialIcons, FontAwesome, AntDesign } from '@expo/vector-icons';
```

### Cách render cơ bản
```jsx
<Ionicons name="home" size={24} color="#000000" />
<MaterialIcons name="edit" size={24} color="#33B5E5" />
<FontAwesome name="trash" size={24} color="#FF4444" />
<AntDesign name="checkcircle" size={24} color="#00C851" />
```

### Ví dụ dùng trong nút bấm (TouchableOpacity)
```jsx
<TouchableOpacity onPress={handleDelete}>
  <Ionicons name="trash-outline" size={24} color="#FF4444" />
</TouchableOpacity>
```

### Một số icon hay dùng — thao tác chung

| Chức năng | Thư viện | Tên icon |
|-----------|----------|----------|
| Trang chủ | Ionicons | `home` / `home-outline` |
| Thêm mới | Ionicons | `add-circle` / `add` |
| Sửa | MaterialIcons | `edit` |
| Xóa | Ionicons | `trash` / `trash-outline` |
| Quay lại | Ionicons | `arrow-back` |
| Lưu | Ionicons | `checkmark-done` / `save` |
| Tìm kiếm | Ionicons | `search` |
| Cài đặt | Ionicons | `settings-outline` |
| Yêu thích | Ionicons | `heart` / `heart-outline` |
| Đóng / Hủy | Ionicons | `close` / `close-circle-outline` |
| Menu | Ionicons | `menu` |
| Thông báo | Ionicons | `notifications-outline` |
| Lịch | Ionicons | `calendar-outline` |
| Đăng xuất | Ionicons | `log-out-outline` |

### Icon cho các field thông tin thường gặp

| Field | Thư viện | Tên icon |
|-------|----------|----------|
| Tên (name) | Ionicons | `person-outline` / `person-circle-outline` |
| Địa chỉ (address) | Ionicons | `location-outline` / `home-outline` |
| Số điện thoại (phone) | Ionicons | `call-outline` |
| Email | Ionicons | `mail-outline` |
| Website / Link | Ionicons | `link-outline` / `globe-outline` |
| Mật khẩu (password) | Ionicons | `lock-closed-outline` |
| Ngày sinh / Ngày tháng | Ionicons | `calendar-outline` |
| Giới tính | MaterialIcons | `wc` |
| Giá tiền | MaterialIcons | `attach-money` |
| Ghi chú / Mô tả | Ionicons | `document-text-outline` |
| Ảnh / Hình | Ionicons | `image-outline` |
| Danh mục (category) | Ionicons | `pricetag-outline` |
| Số lượng | Ionicons | `layers-outline` |
| Trạng thái đã ghé (visited) | Ionicons | `checkmark-circle` / `checkmark-circle-outline` |

### Icon đánh giá (Rating) — dùng ngôi sao

```jsx
import { Ionicons } from '@expo/vector-icons';

// Icon 1 sao đơn
<Ionicons name="star" size={20} color="#FFBB33" />       // sao đầy (đã chọn)
<Ionicons name="star-outline" size={20} color="#9E9E9E" /> // sao rỗng (chưa chọn)
<Ionicons name="star-half" size={20} color="#FFBB33" />    // sao nửa
```

Render dãy 5 sao động theo số điểm `rating`:
```jsx
const renderStars = (rating) => {
  return [1, 2, 3, 4, 5].map((i) => (
    <Ionicons
      key={i}
      name={i <= rating ? 'star' : 'star-outline'}
      size={20}
      color="#FFBB33"
      style={{ marginRight: 2 }}
    />
  ));
};

// Sử dụng trong component
<View style={{ flexDirection: 'row' }}>
  {renderStars(item.rating)}
</View>
```

Cho phép người dùng **bấm chọn số sao** (dùng trong trang Add/Edit):
```jsx
<View style={{ flexDirection: 'row' }}>
  {[1, 2, 3, 4, 5].map((i) => (
    <TouchableOpacity key={i} onPress={() => setFormData({ ...formData, rating: i })}>
      <Ionicons
        name={i <= formData.rating ? 'star' : 'star-outline'}
        size={28}
        color="#FFBB33"
        style={{ marginRight: 4 }}
      />
    </TouchableOpacity>
  ))}
</View>
```

> 🔎 Xem đầy đủ danh sách icon tại: https://icons.expo.fyi