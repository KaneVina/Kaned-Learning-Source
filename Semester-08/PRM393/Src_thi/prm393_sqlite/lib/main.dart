import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config.dart';
import 'ui/home_screen.dart';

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
    return MaterialApp(
      title: kAppTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Đổi màu chủ đạo: sửa kPrimaryColor trong config.dart
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
        scaffoldBackgroundColor: kBackgroundColor,
      ),
      home: const HomeScreen(),
    );
  }
}
