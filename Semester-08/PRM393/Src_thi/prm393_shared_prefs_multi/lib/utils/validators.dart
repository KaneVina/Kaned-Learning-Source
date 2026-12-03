import '../config.dart';
import '../model/field_def.dart';
import 'date_utils.dart';

// =====================================================================
// VALIDATE dùng chung cho form Add + Edit, sinh từ khai báo FieldDef.
// Tắt hết validate: kEnableValidation = false (config.dart).
// Thông báo: "<label> is required", "<label> must be a number",
// "<label> must be between a and b", "<label> must be greater than a"...
// Muốn câu chữ khác: đặt `error: '...'` trong FieldDef của field đó.
// =====================================================================

/// Trả về chữ báo lỗi, hoặc null nếu hợp lệ
String? validateField(FieldDef field, String? value) {
  if (!kEnableValidation) return null;
  final text = value?.trim() ?? '';
  final label = field.label;

  if (field.type == FieldType.boolean) return null;
  if (text.isEmpty) {
    return field.required ? '$label is required' : null;
  }

  switch (field.type) {
    case FieldType.integer:
      final number = int.tryParse(text);
      if (number == null) return '$label must be a number';
      return _checkRange(field, number);
    case FieldType.decimal:
      final number = double.tryParse(text.replaceAll(',', '.'));
      if (number == null) return '$label must be a number';
      return _checkRange(field, number);
    case FieldType.date:
      final date = parseDate(text);
      if (date == null) return '$label must be a valid date ($kDateFormat)';
      if (field.futureOnly && date.isBefore(today())) {
        return '$label cannot be in the past';
      }
      if (field.pastOnly && date.isAfter(today())) {
        return '$label cannot be in the future';
      }
      return null;
    case FieldType.text:
    case FieldType.multiline:
    case FieldType.dropdown:
      final pattern = field.pattern;
      if (pattern != null && !RegExp(pattern).hasMatch(text)) {
        return field.error ?? '$label is invalid';
      }
      return null;
    case FieldType.boolean:
    case FieldType.reference:
      return null;
  }
}

String? _checkRange(FieldDef field, num number) {
  final min = field.min;
  final max = field.max;
  final tooSmall =
      min != null && (field.minExclusive ? number <= min : number < min);
  final tooBig = max != null && number > max;
  if (!tooSmall && !tooBig) return null;
  if (field.error != null) return field.error;
  final label = field.label;
  if (min != null && max != null && !field.minExclusive) {
    return '$label must be between ${_show(min)} and ${_show(max)}';
  }
  if (tooSmall) {
    return field.minExclusive
        ? '$label must be greater than ${_show(min)}'
        : '$label must be at least ${_show(min)}';
  }
  return '$label must be at most ${_show(max)}';
}

String _show(num? value) {
  if (value == null) return '';
  return value == value.roundToDouble() ? value.toInt().toString() : '$value';
}
