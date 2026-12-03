import 'package:flutter/material.dart';

/// Hiện SnackBar. Truyền vào ScaffoldMessengerState đã lấy TRƯỚC khi `await`
/// (tránh lỗi dùng BuildContext sau async gap).
void showSnack(
  ScaffoldMessengerState messenger,
  String message, {
  bool isError = false,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
}
