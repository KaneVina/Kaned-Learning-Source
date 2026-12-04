# README — Bộ code mẫu (chỉ dành cho giáo viên đối chiếu)

## Cách chạy để kiểm tra

```bash
npx create-expo-app MMA301PRE_GiaiMau
cd MMA301PRE_GiaiMau

npx expo install @react-native-async-storage/async-storage
npm install @react-navigation/native @react-navigation/bottom-tabs @react-navigation/native-stack
npx expo install react-native-screens react-native-safe-area-context
npx expo install @react-native-community/datetimepicker
npx expo install @expo/vector-icons
npm install react-native-chart-kit
npx expo install react-native-svg
```

Sau đó copy đè các file trong thư mục `src/` và file `App.js` của bộ giải mẫu này vào project vừa tạo, rồi chạy:

```bash
npx expo start
```

## Đối chiếu theo Task
- **Task 1 (Home)**: `src/screens/HomeScreen.js` — FlatList, sort giảm dần theo date, nút xoá có Alert xác nhận.
- **Task 2 (Add Expense)**: `src/screens/AddExpenseScreen.js` — form, DateTimePicker, category chip, Alert xác nhận trước khi lưu, reset form sau khi lưu.
- **Task 3 (Summary)**: `src/screens/SummaryScreen.js` — PieChart theo react-native-chart-kit, tổng tháng hiện tại, tap vào legend category để xem list (thay cho tap trực tiếp lên lát pie, vì thư viện free không hỗ trợ sẵn onSlicePress — đây là điểm cần lưu ý khi chấm, có thể chấp nhận cách làm tương đương).
- **Task 4 (Favorite)**: nút tim trong `HomeScreen.js` (toggleFavorite) + `src/screens/FavoriteExpensesScreen.js`.
- **Task 5 (Detail)**: `src/screens/ExpenseDetailScreen.js`, điều hướng từ tên/số tiền trong `HomeScreen.js`.
- **Navigation**: `App.js` — Bottom Tabs (Home, Add Expense, Summary) lồng trong Stack Navigator để mở được ExpenseDetail và FavoriteExpenses.

## Lưu ý khi chấm
- id được sinh bằng `Date.now().toString()` thay vì số nguyên tăng dần 1,2,3 — vẫn hợp lệ vì đề chỉ yêu cầu "unique identifier".
- Đây là 1 cách giải tham khảo; học sinh có thể dùng thư viện Picker khác (`@react-native-picker/picker`) hoặc cách vẽ pie chart khác (`react-native-svg-charts`, `victory-native`...) miễn đáp ứng đúng yêu cầu chức năng của đề.
