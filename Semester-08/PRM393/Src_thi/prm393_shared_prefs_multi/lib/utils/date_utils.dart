import '../config.dart';

/// DateTime -> chữ theo kDateFormat (ví dụ 2026-11-06 hoặc 06/11/2026)
String formatDate(DateTime date) {
  return kDateFormat
      .replaceAll('yyyy', date.year.toString().padLeft(4, '0'))
      .replaceAll('MM', date.month.toString().padLeft(2, '0'))
      .replaceAll('dd', date.day.toString().padLeft(2, '0'));
}

/// Chữ theo kDateFormat -> DateTime. Sai định dạng hoặc ngày không có thật
/// (31/02) thì trả về null.
DateTime? parseDate(String text) {
  final pattern = StringBuffer('^');
  final order = <String>[];
  var i = 0;
  while (i < kDateFormat.length) {
    if (kDateFormat.startsWith('yyyy', i)) {
      pattern.write(r'(\d{4})');
      order.add('y');
      i += 4;
    } else if (kDateFormat.startsWith('MM', i)) {
      pattern.write(r'(\d{1,2})');
      order.add('M');
      i += 2;
    } else if (kDateFormat.startsWith('dd', i)) {
      pattern.write(r'(\d{1,2})');
      order.add('d');
      i += 2;
    } else {
      pattern.write(RegExp.escape(kDateFormat[i]));
      i += 1;
    }
  }
  pattern.write(r'$');
  final match = RegExp(pattern.toString()).firstMatch(text.trim());
  if (match == null) return null;
  var year = 0, month = 1, day = 1;
  for (var n = 0; n < order.length; n++) {
    final value = int.parse(match.group(n + 1)!);
    if (order[n] == 'y') year = value;
    if (order[n] == 'M') month = value;
    if (order[n] == 'd') day = value;
  }
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

/// Hôm nay, bỏ phần giờ
DateTime today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}
