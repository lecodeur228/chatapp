import 'package:intl/intl.dart';

String formatMessageTime(DateTime? dateTime) {
  if (dateTime == null) return '';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

  if (messageDate == today) {
    return DateFormat('HH.mm').format(dateTime);
  }
  if (messageDate == today.subtract(const Duration(days: 1))) {
    return 'Hier';
  }
  return DateFormat('dd/MM/yy').format(dateTime);
}

String formatChatListTime(DateTime? dateTime) {
  if (dateTime == null) return '';
  return DateFormat('HH.mm').format(dateTime);
}

String formatLastSeen(DateTime? dateTime, {required bool isOnline}) {
  if (isOnline) return 'En ligne';
  if (dateTime == null) return 'Hors ligne';
  return 'Vu ${formatMessageTime(dateTime)}';
}
