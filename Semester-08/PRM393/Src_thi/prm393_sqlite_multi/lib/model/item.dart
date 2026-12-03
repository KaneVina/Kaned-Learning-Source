import '../config.dart';
import 'table_def.dart';

/// 1 dòng dữ liệu của 1 bảng (1 product / 1 category...).
/// Giá trị các field nằm trong [values], key = FieldDef.key khai báo trong
/// TableDef (config.dart). Class này DÙNG CHUNG cho mọi đề: KHÔNG cần sửa.
class Item {
  const Item({required this.table, this.id, required this.values});

  /// Bảng mà dòng này thuộc về
  final TableDef table;

  /// null = chưa lưu (database / bộ đếm sẽ cấp id)
  final int? id;
  final Map<String, Object?> values;

  /// Đọc từ Map thô: dòng SQLite, JSON đã lưu, hoặc 1 phần tử trong dữ liệu mẫu.
  /// Key lạ (không khai báo trong table.fields) bị bỏ qua; field thiếu nhận giá trị mặc định.
  factory Item.fromMap(TableDef table, Map<String, Object?> map) {
    final idValue = map['id'];
    return Item(
      table: table,
      id: idValue is num ? idValue.toInt() : int.tryParse('${idValue ?? ''}'),
      values: {
        for (final field in table.fields)
          field.key: field.normalize(map[field.key]),
      },
    );
  }

  /// Đọc từ JSON đã lưu trong SharedPreferences (cùng cách với fromMap)
  factory Item.fromJson(TableDef table, Map<String, dynamic> json) =>
      Item.fromMap(table, json);

  /// Map để ghi vào SQLite (boolean thành 0 / 1)
  Map<String, Object?> toMap() {
    return {
      'id': id,
      for (final field in table.fields)
        field.key: switch (values[field.key]) {
          final bool value => value ? 1 : 0,
          final Object? value => value,
        },
    };
  }

  /// Map để ghi thành JSON trong SharedPreferences
  Map<String, Object?> toJson() => {'id': id, ...values};

  Item copyWith({int? id}) =>
      Item(table: table, id: id ?? this.id, values: values);

  Object? operator [](String key) => values[key];

  /// Chữ hiển thị của field `key` (kèm prefix / suffix). Rỗng nếu chưa có giá trị.
  /// Field khóa ngoại: hiện số id (muốn hiện TÊN dòng cha thì dùng renderLine
  /// với resolver, xem utils/templates.dart).
  String text(String key) {
    final field = table.field(key);
    if (field != null) return field.display(values[key]);
    return '${values[key] ?? ''}';
  }
}

/// Trỏ tới 1 dòng cụ thể (bảng + id), dùng khi xóa nhiều dòng một lúc
class RowRef {
  const RowRef(this.table, this.id);

  final TableDef table;
  final int id;
}

/// Dấu vân tay của cấu trúc dữ liệu = MỌI bảng + field + kDataVersion.
/// Tên file database (SQLite) và key lưu (SharedPreferences) có chứa chuỗi này,
/// nên ĐỔI ĐỀ (hoặc tăng kDataVersion) là app tự dùng chỗ lưu mới
/// và nạp lại dữ liệu mẫu, KHÔNG phải Clear data.
String schemaSignature() {
  final text = StringBuffer('multi|$kDataVersion');
  for (final table in kTables) {
    text.write('|#${table.name}');
    for (final field in table.fields) {
      text.write(
        '|${field.key}:${field.type.name}:${field.required}:${field.refTable ?? ''}',
      );
    }
  }
  var hash = 7;
  for (final unit in text.toString().codeUnits) {
    hash = (hash * 31 + unit) & 0x3FFFFFFF;
  }
  return hash.toRadixString(16);
}
