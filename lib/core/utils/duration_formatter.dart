/// Formats [Duration] into human-readable time strings.
class DurationFormatter {
  DurationFormatter._();

  /// Formats duration as "MM:SS" or "H:MM:SS" if >= 1 hour.
  ///
  /// Examples:
  /// - 0 seconds → "00:00"
  /// - 65 seconds → "01:05"
  /// - 3661 seconds → "1:01:01"
  static String format(Duration duration) {
    final totalSeconds = duration.inSeconds.abs();
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '$hours:${_pad(minutes)}:${_pad(seconds)}';
    }
    return '${_pad(minutes)}:${_pad(seconds)}';
  }

  /// Formats total seconds as "MM:SS" or "H:MM:SS".
  static String fromSeconds(int totalSeconds) {
    return format(Duration(seconds: totalSeconds));
  }

  static String _pad(int n) => n.toString().padLeft(2, '0');
}
