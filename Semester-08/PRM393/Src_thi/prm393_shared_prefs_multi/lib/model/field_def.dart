import 'package:flutter/material.dart';

/// Kiểu dữ liệu của 1 field.
///  text      chữ 1 dòng            -> cột TEXT
///  multiline chữ nhiều dòng        -> cột TEXT
///  integer   số nguyên             -> cột INTEGER
///  decimal   số thực (4.5, 19.99)  -> cột REAL
///  date      ngày (chọn bằng lịch) -> cột TEXT, định dạng = kDateFormat
///  dropdown  chọn trong danh sách  -> cột TEXT (danh sách = options)
///  boolean   bật / tắt (Yes / No)  -> cột INTEGER 0/1
///  reference chọn 1 dòng của BẢNG KHÁC (khóa ngoại) -> cột INTEGER (lưu id dòng đó),
///            kèm `refTable: 'tên bảng cha'`. Form hiện dropdown, card / Detail hiện TÊN dòng cha.
enum FieldType {
  text,
  multiline,
  integer,
  decimal,
  date,
  dropdown,
  boolean,
  reference,
}

/// Khai báo 1 field của đề (1 cột trong bảng = 1 ô trong form).
/// Danh sách field nằm trong từng `TableDef` ở `kTables` (config.dart). KHÔNG cần sửa file này.
class FieldDef {
  const FieldDef({
    required this.key,
    required this.label,
    this.type = FieldType.text,
    this.icon = Icons.edit_outlined,
    this.required = true,
    this.searchable = false,
    this.options = const <String>[],
    this.min,
    this.max,
    this.minExclusive = false,
    this.prefix = '',
    this.suffix = '',
    this.lockOnEdit = false,
    this.futureOnly = false,
    this.pastOnly = false,
    this.defaultValue,
    this.pattern,
    this.error,
    this.refTable,
  });

  /// Tên key trong JSON của đề = tên cột trong bảng (viết đúng chữ hoa / thường)
  final String key;

  /// Nhãn hiển thị trong form, màn Detail, thông báo lỗi ("<label> is required")
  final String label;

  final FieldType type;

  /// Icon đầu ô nhập trong form
  final IconData icon;

  /// true = bắt buộc nhập (form báo "<label> is required")
  final bool required;

  /// true = ô tìm kiếm ở Home tìm trong field này
  final bool searchable;

  /// Chỉ cho dropdown: danh sách lựa chọn (phần tử đầu = mặc định)
  final List<String> options;

  /// Chỉ cho số: giá trị nhỏ nhất / lớn nhất cho phép (null = không giới hạn)
  final num? min;
  final num? max;

  /// true = phải LỚN HƠN min (ví dụ min: 0 + minExclusive: true = "greater than 0")
  final bool minExclusive;

  /// Chữ thêm trước / sau khi HIỂN THỊ (không lưu vào dữ liệu).
  /// Ví dụ prefix: '\$' hoặc suffix: ' USD', ' months'
  final String prefix;
  final String suffix;

  /// true = màn Edit hiện field này nhưng KHÓA, không cho sửa
  /// (đề kiểu "chỉ được sửa ngày hết hạn")
  final bool lockOnEdit;

  /// Chỉ cho date: chỉ cho chọn từ hôm nay trở đi / từ hôm nay trở về trước
  final bool futureOnly;
  final bool pastOnly;

  /// Giá trị điền sẵn khi Add (text / số / true / false / chữ trong options)
  final Object? defaultValue;

  /// Chỉ cho text: biểu thức chính quy giá trị phải khớp, ví dụ r'^\d{10}$'
  final String? pattern;

  /// Thông báo lỗi riêng khi sai khoảng min / max hoặc sai pattern
  /// (null = tự sinh: "<label> must be between 1 and 10"...)
  final String? error;

  /// Chỉ cho reference: `name` của bảng CHA (TableDef.name), ví dụ 'categories'
  final String? refTable;

  bool get isNumber => type == FieldType.integer || type == FieldType.decimal;

  /// Kiểu cột SQLite
  String get sqlType {
    switch (type) {
      case FieldType.integer:
      case FieldType.boolean:
      case FieldType.reference:
        return 'INTEGER';
      case FieldType.decimal:
        return 'REAL';
      case FieldType.text:
      case FieldType.multiline:
      case FieldType.date:
      case FieldType.dropdown:
        return 'TEXT';
    }
  }

  /// Giá trị dùng khi dữ liệu thiếu field bắt buộc
  Object get fallback {
    switch (type) {
      case FieldType.integer:
      case FieldType.reference:
        return 0;
      case FieldType.decimal:
        return 0.0;
      case FieldType.boolean:
        return false;
      case FieldType.dropdown:
        return options.isNotEmpty ? options.first : '';
      case FieldType.text:
      case FieldType.multiline:
      case FieldType.date:
        return '';
    }
  }

  /// Ép giá trị thô (từ JSON, SQLite, hoặc ô nhập) về đúng kiểu của field.
  /// Thiếu / sai kiểu: field bắt buộc nhận giá trị mặc định, field không bắt
  /// buộc nhận null. Nhờ vậy dữ liệu mẫu có "year": "1889" hay "price": 999
  /// cho cột số thực vẫn đọc được.
  Object? normalize(Object? raw) {
    final value = _coerce(raw);
    if (value != null) return value;
    // Khóa ngoại chưa chọn thì để null (form bắt buộc chọn nếu required)
    if (type == FieldType.reference) return null;
    return required ? fallback : null;
  }

  Object? _coerce(Object? raw) {
    if (raw == null) return null;
    switch (type) {
      case FieldType.integer:
      case FieldType.reference:
        if (raw is num) return raw.isFinite ? raw.toInt() : null;
        if (raw is bool) return raw ? 1 : 0;
        final text = '$raw'.trim();
        return int.tryParse(text) ?? double.tryParse(text)?.toInt();
      case FieldType.decimal:
        if (raw is num) return raw.isFinite ? raw.toDouble() : null;
        return double.tryParse('$raw'.trim().replaceAll(',', '.'));
      case FieldType.boolean:
        if (raw is bool) return raw;
        if (raw is num) return raw != 0;
        final text = '$raw'.trim().toLowerCase();
        if (text == 'true' || text == '1' || text == 'yes') return true;
        if (text == 'false' || text == '0' || text == 'no') return false;
        return null;
      case FieldType.text:
      case FieldType.multiline:
      case FieldType.date:
      case FieldType.dropdown:
        return '$raw';
    }
  }

  /// Giá trị dạng chữ KHÔNG kèm prefix / suffix (điền vào ô nhập khi Edit)
  String plainText(Object? value) {
    if (value == null) return '';
    if (value is bool) return value ? 'Yes' : 'No';
    if (value is double) {
      return value == value.roundToDouble() && value.abs() < 1e15
          ? value.toInt().toString()
          : value.toString();
    }
    return '$value';
  }

  /// Chữ hiển thị trong danh sách / Detail (kèm prefix, suffix). Rỗng = không có giá trị
  String display(Object? value) {
    final text = plainText(value);
    if (text.isEmpty) return '';
    if (value is bool) return text;
    return '$prefix$text$suffix';
  }
}
