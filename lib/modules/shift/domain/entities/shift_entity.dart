class ShiftEntity {
  const ShiftEntity({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String organizationId;
  final String name;
  final String startTime;
  final String endTime;
  final int capacity;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int? get durationMinutes {
    final start = _timeToMinutes(startTime);
    final end = _timeToMinutes(endTime);
    if (start == null || end == null || start == end) return null;
    return end > start ? end - start : end + 1440 - start;
  }

  bool get crossesMidnight {
    final start = _timeToMinutes(startTime);
    final end = _timeToMinutes(endTime);
    return start != null && end != null && end < start;
  }

  String? get formattedDuration {
    final minutes = durationMinutes;
    if (minutes == null) return null;
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) return '$hours jam';
    return '$hours jam $remainingMinutes menit';
  }
}

int? _timeToMinutes(String value) {
  final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(value);
  if (match == null) return null;
  return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
}
