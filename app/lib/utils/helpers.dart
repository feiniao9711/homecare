import 'package:intl/intl.dart';

String formatTime(String? iso) {
  if (iso == null) return '-';
  try {
    final dt = DateTime.parse(iso);
    return DateFormat('MM-dd HH:mm:ss').format(dt);
  } catch (_) {
    return iso;
  }
}

String maskPhone(String phone) {
  if (phone.length != 11) return phone;
  return '${phone.substring(0, 3)}****${phone.substring(7)}';
}
