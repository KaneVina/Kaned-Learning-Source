import '../config.dart';
import '../model/field_def.dart';

/// Kiểm tra khai báo trong config.dart. Trả về danh sách lỗi (rỗng = ổn).
/// Có lỗi thì app hiện màn "Lỗi cấu hình" liệt kê từng lỗi thay vì chạy sai.
List<String> configProblems() {
  final problems = <String>[];
  if (kTables.isEmpty) {
    problems.add('kTables đang rỗng: cần khai báo ít nhất 1 bảng (TableDef).');
    return problems;
  }
  final names = <String>{};
  for (final table in kTables) {
    final label = 'Bảng "${table.name}"';
    if (table.name.trim().isEmpty) {
      problems.add('Có bảng chưa đặt `name`.');
    }
    if (!names.add(table.name.toLowerCase())) {
      problems.add('$label: trùng `name` với bảng khác.');
    }
    if (table.fields.isEmpty) {
      problems.add('$label: `fields` đang rỗng.');
    }
    final keys = <String>{};
    for (final field in table.fields) {
      if (field.key == 'id') {
        problems.add(
          '$label: không khai báo field `id` (cột id tự có). Xóa FieldDef đó.',
        );
      }
      if (!keys.add(field.key)) {
        problems.add('$label: field `${field.key}` khai báo 2 lần.');
      }
      if (field.type == FieldType.reference) {
        final target = field.refTable;
        if (target == null) {
          problems.add(
            '$label: field `${field.key}` kiểu reference nhưng thiếu `refTable: \'tên bảng cha\'`.',
          );
        } else if (!kTables.any((other) => other.name == target)) {
          problems.add(
            '$label: field `${field.key}` có refTable: \'$target\' nhưng không có bảng nào tên "$target" trong kTables.',
          );
        }
      } else if (field.refTable != null) {
        problems.add(
          '$label: field `${field.key}` có `refTable` nhưng không phải `type: FieldType.reference`.',
        );
      }
    }
    if (table.field(table.titleKey) == null) {
      problems.add(
        '$label: titleKey \'${table.titleKey}\' không trùng `key` của field nào.',
      );
    }
  }
  return problems;
}
