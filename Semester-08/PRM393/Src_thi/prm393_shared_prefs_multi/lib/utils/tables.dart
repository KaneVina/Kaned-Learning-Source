import '../config.dart';
import '../model/field_def.dart';
import '../model/table_def.dart';

/// Tìm bảng theo `name` (TableDef.name). Không có thì báo lỗi rõ ràng.
TableDef tableByName(String name) {
  for (final table in kTables) {
    if (table.name == name) return table;
  }
  throw StateError('Không có bảng "$name" trong kTables (config.dart)');
}

/// 1 quan hệ "bảng con -> bảng cha": field [field] của bảng [table] trỏ tới bảng cha
class ChildLink {
  const ChildLink(this.table, this.field);

  final TableDef table;
  final FieldDef field;
}

/// Mọi (bảng con, field khóa ngoại) đang trỏ tới bảng [parent]
/// (kể cả bảng tự trỏ tới chính nó, ví dụ danh mục cha - con).
List<ChildLink> childLinksOf(TableDef parent) {
  return [
    for (final table in kTables)
      for (final field in table.refFields)
        if (field.refTable == parent.name) ChildLink(table, field),
  ];
}
