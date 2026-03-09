import 'package:intl/intl.dart';

abstract final class AppDateUtils {
  static int daysTogether(DateTime anniversaryDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final anniversary = DateTime(
      anniversaryDate.year,
      anniversaryDate.month,
      anniversaryDate.day,
    );
    return today.difference(anniversary).inDays;
  }

  static DateTime nextAnniversary(DateTime anniversaryDate) {
    final now = DateTime.now();
    final thisYear = DateTime(now.year, anniversaryDate.month, anniversaryDate.day);
    if (thisYear.isAfter(now)) return thisYear;
    return DateTime(now.year + 1, anniversaryDate.month, anniversaryDate.day);
  }

  static int daysUntilAnniversary(DateTime anniversaryDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final next = nextAnniversary(anniversaryDate);
    return next.difference(today).inDays;
  }

  static bool isAnniversaryToday(DateTime anniversaryDate) {
    final now = DateTime.now();
    return now.month == anniversaryDate.month && now.day == anniversaryDate.day;
  }

  static String formatMessageTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inDays == 0) return DateFormat('h:mm a').format(dateTime);
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return DateFormat('EEEE').format(dateTime);
    return DateFormat('MMM d').format(dateTime);
  }

  static String formatMemoryDate(DateTime dateTime) =>
      DateFormat('MMMM d, yyyy').format(dateTime);

  static String formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  static String formatRelativeDate(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dateTime);
  }

  static String formatDateSeparator(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final diff = today.difference(messageDay).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return DateFormat('EEEE').format(dateTime);
    return DateFormat('MMMM d, yyyy').format(dateTime);
  }
}
