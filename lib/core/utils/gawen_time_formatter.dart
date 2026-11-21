abstract final class GawenTimeFormatter {
  static final _timePattern = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$');

  static String format24Hour(String? value, {String fallback = '--:--'}) {
    final match = _timePattern.firstMatch(value?.trim() ?? '');
    if (match == null) return fallback;

    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final second = int.tryParse(match.group(3) ?? '0')!;
    if (hour > 23 || minute > 59 || second > 59) return fallback;

    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }
}
