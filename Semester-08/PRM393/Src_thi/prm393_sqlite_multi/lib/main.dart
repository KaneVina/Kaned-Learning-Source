import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config.dart';
import 'ui/app_shell.dart';
import 'ui/config_error_screen.dart';
import 'utils/config_check.dart';

void main() {
  // Bảo đảm Flutter binding đã sẵn sàng trước khi dùng plugin (SharedPreferences / SQLite)
  WidgetsFlutterBinding.ensureInitialized();
  // ProviderScope: bắt buộc để dùng Riverpod
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Khai báo trong config.dart sai (thiếu bảng cha, titleKey không có...) thì báo rõ
    final problems = configProblems();
    return MaterialApp(
      title: kAppTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Đổi màu chủ đạo: sửa kPrimaryColor trong config.dart
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
        scaffoldBackgroundColor: kBackgroundColor,
      ),
      home: problems.isEmpty
          ? const AppShell()
          : ConfigErrorScreen(problems: problems),
    );
  }
}
