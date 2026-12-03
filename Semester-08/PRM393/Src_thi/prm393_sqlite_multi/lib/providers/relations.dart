import '../config.dart';
import '../model/field_def.dart';
import '../model/item.dart';
import '../model/table_def.dart';
import '../utils/tables.dart';

/// Nơi lưu dữ liệu (SQLite hoặc SharedPreferences) cung cấp hàm này
/// để tìm các dòng con trỏ tới 1 dòng cha.
abstract interface class RowStore {
  /// Các dòng của bảng [table] có field [field] == [id]
  Future<List<Item>> findByRef(TableDef table, FieldDef field, int id);
}

/// Bị chặn xóa vì dòng cha còn dòng con (DeleteRule.restrict)
class DeleteBlockedException implements Exception {
  const DeleteBlockedException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kế hoạch xóa: các dòng sẽ bị xóa (dòng con trước, dòng được chọn sau cùng)
class DeletePlan {
  const DeletePlan(this.rows);

  final List<RowRef> rows;

  /// Tên các bảng khác (ngoài bảng của dòng được chọn) có dòng bị xóa theo
  Set<String> otherTables(String ownTable) => {
    for (final row in rows)
      if (row.table.name != ownTable) row.table.name,
  };
}

/// Lập kế hoạch xóa dòng [id] của bảng [table].
///  - Không có dòng con: chỉ xóa chính nó.
///  - Có dòng con + [rule] = restrict: ném DeleteBlockedException (không xóa gì).
///  - Có dòng con + [rule] = cascade: xóa luôn con, cháu... (an toàn với vòng lặp).
Future<DeletePlan> planDelete(
  RowStore store,
  TableDef table,
  int id, {
  required DeleteRule rule,
}) async {
  final rows = <RowRef>[RowRef(table, id)];
  final seen = <String>{'${table.name}:$id'};
  final directCounts = <TableDef, int>{};
  for (var index = 0; index < rows.length; index++) {
    final current = rows[index];
    for (final link in childLinksOf(current.table)) {
      final children = await store.findByRef(
        link.table,
        link.field,
        current.id,
      );
      for (final child in children) {
        final childId = child.id;
        if (childId == null || !seen.add('${link.table.name}:$childId')) {
          continue;
        }
        rows.add(RowRef(link.table, childId));
        if (index == 0) {
          directCounts[link.table] = (directCounts[link.table] ?? 0) + 1;
        }
      }
    }
  }
  if (rows.length > 1 && rule == DeleteRule.restrict) {
    final usedBy = [
      for (final entry in directCounts.entries)
        '${entry.value} ${entry.value == 1 ? entry.key.itemName.toLowerCase() : entry.key.itemNamePlural}',
    ].join(', ');
    throw DeleteBlockedException(
      kDeleteBlockedMessage
          .replaceAll('{item}', table.itemName)
          .replaceAll('{usedBy}', usedBy),
    );
  }
  return DeletePlan(rows.reversed.toList());
}
