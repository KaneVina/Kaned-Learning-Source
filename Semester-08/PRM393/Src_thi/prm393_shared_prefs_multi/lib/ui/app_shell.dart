import 'package:flutter/material.dart';

import '../config.dart';
import 'home_screen.dart';

/// Khung app: MỖI BẢNG trong kTables (config.dart) = 1 tab ở thanh dưới đáy.
/// Chỉ có 1 bảng thì không hiện thanh tab. Tên + icon tab lấy từ TableDef
/// (tabLabel, icon). KHÔNG cần sửa file này khi đổi đề.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (kTables.length == 1) return HomeScreen(table: kTables.first);
    final index = _index < kTables.length ? _index : 0;
    return Scaffold(
      // IndexedStack giữ nguyên trạng thái từng tab (chữ đang tìm, vị trí cuộn...)
      body: IndexedStack(
        index: index,
        children: [for (final table in kTables) HomeScreen(table: table)],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          for (final table in kTables)
            NavigationDestination(
              icon: Icon(table.icon),
              label: table.tabLabel,
            ),
        ],
      ),
    );
  }
}
