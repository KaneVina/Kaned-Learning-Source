import '../model/field_def.dart';
import '../model/item.dart';
import '../model/table_def.dart';
import 'tables.dart';

// =====================================================================
// DÒNG MẪU cho card (cardLines) và màn Detail (detailLines) trong TableDef.
// Mỗi dòng là chữ thường, {key} được thay bằng giá trị field có key đó
// (kèm prefix / suffix khai báo trong FieldDef). Ví dụ:
//   'Brand: {brand} - Giá: {price}'   ->   Brand: Apple - Giá: 999
// Field khóa ngoại (reference):
//   '{categoryId}'              -> TÊN dòng cha (vd Dairy), không phải số id
//   '{categoryId.description}'  -> field `description` của dòng cha
// =====================================================================

final RegExp _placeholder = RegExp(r'\{(\w+)(?:\.(\w+))?\}');

/// Hàm tra giá trị của dòng cha: field khóa ngoại [field] đang trỏ tới [id];
/// [parentKey] = key field của dòng cha (null = field tiêu đề của bảng cha).
/// Trả về chữ rỗng nếu không tìm thấy dòng cha.
typedef RefResolver = String Function(
  FieldDef field,
  Object? id,
  String? parentKey,
);

/// Tạo resolver từ danh sách dòng của các bảng cha (key = TableDef.name)
RefResolver makeResolver(Map<String, List<Item>> itemsByTable) {
  return (FieldDef field, Object? id, String? parentKey) {
    final tableName = field.refTable;
    if (tableName == null || id == null) return '';
    final parents = itemsByTable[tableName];
    if (parents == null) return '';
    for (final parent in parents) {
      if (parent.id != id) continue;
      final key = parentKey ?? parent.table.titleKey;
      final parentField = parent.table.field(key);
      return parentField == null ? '' : parentField.display(parent[key]);
    }
    return '';
  };
}

/// Chữ hiển thị của 1 field trong 1 dòng: field khóa ngoại thì hiện TÊN dòng cha
/// (khi có [resolve]); các loại khác hiện giá trị kèm prefix / suffix.
String itemFieldText(Item item, FieldDef field, RefResolver? resolve) {
  if (field.type == FieldType.reference && resolve != null) {
    return resolve(field, item[field.key], null);
  }
  return item.text(field.key);
}

/// Điền giá trị vào 1 dòng mẫu.
///  - Dòng có {key} mà MỌI field đều trống -> trả về null (dòng bị bỏ, không hiện
///    "Brand:  - Giá:" trống trơn).
///  - {key} gõ sai (không có trong bảng) -> giữ nguyên chữ {key} để bạn thấy lỗi.
String? renderLine(String template, Item item, {RefResolver? resolve}) {
  var hasPlaceholder = false;
  var anyValue = false;
  final text = template.replaceAllMapped(_placeholder, (match) {
    hasPlaceholder = true;
    final key = match.group(1)!;
    final parentKey = match.group(2);
    final field = item.table.field(key);
    if (field == null) {
      anyValue = true;
      return match.group(0)!;
    }
    String value;
    if (parentKey != null) {
      // {khóa_ngoại.field_của_cha}: chỉ hợp lệ với field khóa ngoại + field có thật ở bảng cha
      final parentTable = field.type == FieldType.reference
          ? _parentTable(field)
          : null;
      if (parentTable == null || parentTable.field(parentKey) == null) {
        anyValue = true;
        return match.group(0)!;
      }
      value = resolve == null ? '' : resolve(field, item[key], parentKey);
    } else {
      value = itemFieldText(item, field, resolve);
    }
    if (value.isNotEmpty) anyValue = true;
    return value;
  });
  if (hasPlaceholder && !anyValue) return null;
  return text;
}

/// Điền nhiều dòng mẫu, bỏ các dòng trống
List<String> renderLines(
  List<String> templates,
  Item item, {
  RefResolver? resolve,
}) {
  final lines = <String>[];
  for (final template in templates) {
    final line = renderLine(template, item, resolve: resolve);
    if (line != null) lines.add(line);
  }
  return lines;
}

TableDef? _parentTable(FieldDef field) {
  final name = field.refTable;
  if (name == null) return null;
  try {
    return tableByName(name);
  } on StateError {
    return null;
  }
}
