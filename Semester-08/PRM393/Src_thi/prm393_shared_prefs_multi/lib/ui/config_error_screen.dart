import 'package:flutter/material.dart';

/// Hiện khi khai báo trong config.dart sai (xem utils/config_check.dart).
/// Liệt kê từng lỗi để sửa, thay vì để app chạy sai hoặc crash.
class ConfigErrorScreen extends StatelessWidget {
  const ConfigErrorScreen({super.key, required this.problems});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lỗi cấu hình (config.dart)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Sửa các lỗi dưới đây trong lib/config.dart rồi Stop + Run lại:',
          ),
          const SizedBox(height: 12),
          for (final problem in problems)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(problem),
              ),
            ),
        ],
      ),
    );
  }
}
