import 'package:flutter/material.dart';

import '../../config.dart';

/// AppBar dùng chung cho mọi màn.
///  - subtitle != null: thêm dòng chữ nhỏ dưới tiêu đề (kHomeSubtitle...)
///  - kColoredAppBar = true: nền màu kPrimaryColor + chữ trắng
AppBar buildAppBar(String title, {String? subtitle, List<Widget>? actions}) {
  final colored = kColoredAppBar;
  return AppBar(
    title: subtitle == null
        ? Text(title)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: colored ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
    backgroundColor: colored ? kPrimaryColor : kBackgroundColor,
    foregroundColor: colored ? Colors.white : null,
    scrolledUnderElevation: 0,
    actions: actions,
  );
}
