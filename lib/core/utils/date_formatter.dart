/// Formats dates into human-readable relative time strings (zh-TW).
class DateFormatter {
  DateFormatter._();

  /// Returns a relative time string like "5分鐘前", "3小時前", "2天前", "4月20日".
  ///
  /// [dateTime] is compared against [now] (defaults to DateTime.now()).
  static String relativeTime(DateTime dateTime, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(dateTime);

    if (diff.isNegative) {
      return _formatDate(dateTime);
    }

    if (diff.inMinutes < 1) {
      return '剛剛';
    }

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分鐘前';
    }

    if (diff.inHours < 24) {
      return '${diff.inHours}小時前';
    }

    if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    }

    return _formatDate(dateTime);
  }

  /// Formats as "M月D日" (e.g. "4月20日").
  static String _formatDate(DateTime dateTime) {
    return '${dateTime.month}月${dateTime.day}日';
  }

  /// Formats as full date "YYYY年M月D日" (e.g. "2026年4月20日").
  static String fullDate(DateTime dateTime) {
    return '${dateTime.year}年${dateTime.month}月${dateTime.day}日';
  }
}
