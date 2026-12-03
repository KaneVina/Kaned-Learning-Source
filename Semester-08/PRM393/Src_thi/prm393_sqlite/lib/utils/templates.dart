import '../config.dart';
import '../model/item.dart';

// =====================================================================
// DÒNG MẪU cho card (kCardLines) và màn Detail (kDetailLines) trong config.dart.
// Mỗi dòng là chữ thường, {key} được thay bằng giá trị field có key đó
// (kèm prefix / suffix khai báo trong FieldDef). Ví dụ:
//   'Brand: {brand} - Giá: {price}'   ->   Brand: Apple - Giá: 999
// =====================================================================

final RegExp _placeholder = RegExp(r'\{(\w+)\}');

/// Điền giá trị vào 1 dòng mẫu.
///  - Dòng có {key} mà MỌI field đều trống -> trả về null (dòng bị bỏ, không hiện
///    "Brand:  - Giá:" trống trơn).
///  - {key} gõ sai (không có trong kFields) -> giữ nguyên chữ {key} để bạn thấy lỗi.
String? renderLine(String template, Item item) {
  var hasPlaceholder = false;
  var anyValue = false;
  final text = template.replaceAllMapped(_placeholder, (match) {
    hasPlaceholder = true;
    final key = match.group(1)!;
    if (!kFields.any((field) => field.key == key)) {
      anyValue = true;
      return match.group(0)!;
    }
    final value = item.text(key);
    if (value.isNotEmpty) anyValue = true;
    return value;
  });
  if (hasPlaceholder && !anyValue) return null;
  return text;
}

/// Điền nhiều dòng mẫu, bỏ các dòng trống
List<String> renderLines(List<String> templates, Item item) {
  final lines = <String>[];
  for (final template in templates) {
    final line = renderLine(template, item);
    if (line != null) lines.add(line);
  }
  return lines;
}
