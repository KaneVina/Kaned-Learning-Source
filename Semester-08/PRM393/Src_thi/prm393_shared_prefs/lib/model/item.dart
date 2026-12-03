import '../config.dart';

/// 1 dòng dữ liệu của đề (1 phone / 1 artwork / 1 sản phẩm...).
/// Giá trị các field nằm trong [values], key = FieldDef.key trong config.dart.
/// Class này DÙNG CHUNG cho mọi đề: KHÔNG cần sửa khi đổi đề.
class Item {
  const Item({this.id, required this.values});

  /// null = chưa lưu (database / bộ đếm sẽ cấp id)
  final int? id;
  final Map<String, Object?> values;

  /// Đọc từ Map thô: dòng SQLite, JSON đã lưu, hoặc 1 phần tử trong dữ liệu mẫu.
  /// Key lạ (không có trong kFields) bị bỏ qua; field thiếu nhận giá trị mặc định.
  factory Item.fromMap(Map<String, Object?> map) {
    final idValue = map['id'];
    return Item(
      id: idValue is num ? idValue.toInt() : int.tryParse('${idValue ?? ''}'),
      values: {
        for (final field in kFields) field.key: field.normalize(map[field.key]),
      },
    );
  }

  /// Đọc từ JSON đã lưu trong SharedPreferences (cùng cách với fromMap)
  factory Item.fromJson(Map<String, dynamic> json) => Item.fromMap(json);

  /// Map để ghi vào SQLite (boolean thành 0 / 1)
  Map<String, Object?> toMap() {
    return {
      'id': id,
      for (final field in kFields)
        field.key: switch (values[field.key]) {
          final bool value => value ? 1 : 0,
          final Object? value => value,
        },
    };
  }

  /// Map để ghi thành JSON trong SharedPreferences
  Map<String, Object?> toJson() => {'id': id, ...values};

  Item copyWith({int? id}) => Item(id: id ?? this.id, values: values);

  Object? operator [](String key) => values[key];

  /// Chữ hiển thị của field `key` (kèm prefix / suffix). Rỗng nếu chưa có giá trị
  String text(String key) {
    for (final field in kFields) {
      if (field.key == key) return field.display(values[key]);
    }
    return '${values[key] ?? ''}';
  }
}

/// Dấu vân tay của cấu trúc dữ liệu = bảng + các field + kDataVersion.
/// Tên file database (SQLite) và key lưu (SharedPreferences) có chứa chuỗi này,
/// nên ĐỔI ĐỀ (hoặc tăng kDataVersion) là app tự dùng chỗ lưu mới
/// và nạp lại dữ liệu mẫu, KHÔNG phải Clear data.
String schemaSignature() {
  final text = StringBuffer('$kTableName|$kDataVersion');
  for (final field in kFields) {
    text.write('|${field.key}:${field.type.name}:${field.required}');
  }
  var hash = 7;
  for (final unit in text.toString().codeUnits) {
    hash = (hash * 31 + unit) & 0x3FFFFFFF;
  }
  return hash.toRadixString(16);
}
