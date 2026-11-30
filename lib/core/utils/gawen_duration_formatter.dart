abstract final class GawenDurationFormatter {
  static String formatMinutes(int minutes) {
    final safeMinutes = minutes < 0 ? 0 : minutes;
    final hours = safeMinutes ~/ 60;
    final remainingMinutes = safeMinutes % 60;

    if (hours == 0) return '$remainingMinutes menit';
    if (remainingMinutes == 0) return '$hours jam';
    return '$hours jam $remainingMinutes menit';
  }
}
