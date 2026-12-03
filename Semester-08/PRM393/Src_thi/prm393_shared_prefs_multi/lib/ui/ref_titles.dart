import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/item.dart';
import '../model/table_def.dart';
import '../providers/item_notifier.dart';
import '../utils/templates.dart';

/// Tạo hàm tra TÊN dòng cha cho field khóa ngoại của bảng [table].
/// Theo dõi các bảng cha nên card / Detail tự cập nhật khi cha đổi tên.
RefResolver watchRefResolver(WidgetRef ref, TableDef table) {
  final parents = <String, List<Item>>{};
  for (final field in table.refFields) {
    final name = field.refTable;
    if (name == null || parents.containsKey(name)) continue;
    parents[name] = ref.watch(itemProvider(name)).value ?? const <Item>[];
  }
  return makeResolver(parents);
}
