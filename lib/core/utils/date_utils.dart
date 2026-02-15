/// Date/time formatting utilities.
class AppDateUtils {
  AppDateUtils._();

  /// Format ISO date string for display (e.g. "Feb 13, 2025 3:45 PM").
  static String formatDateTime(String isoString) {
    try {
      final dt = DateTime.parse(isoString);
      final month = _months[dt.month] ?? '';
      return '$month ${dt.day}, ${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoString;
    }
  }

  static const _months = {
    1: 'Jan', 2: 'Feb', 3: 'Mar', 4: 'Apr', 5: 'May', 6: 'Jun',
    7: 'Jul', 8: 'Aug', 9: 'Sep', 10: 'Oct', 11: 'Nov', 12: 'Dec',
  };
}
