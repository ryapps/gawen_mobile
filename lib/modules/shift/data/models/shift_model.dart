import '../../domain/entities/shift_entity.dart';

class ShiftModel extends ShiftEntity {
  const ShiftModel({
    required super.id,
    required super.organizationId,
    required super.name,
    required super.startTime,
    required super.endTime,
    required super.capacity,
    required super.isActive,
    super.createdAt,
    super.updatedAt,
  });

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final organizationId = json['organizationId'];
    final name = json['name'];
    final startTime = json['startTime'];
    final endTime = json['endTime'];
    final isActive = json['isActive'];
    final capacity = json['capacity'] ?? 1;
    if (id is! String ||
        organizationId is! String ||
        name is! String ||
        startTime is! String ||
        endTime is! String ||
        isActive is! bool ||
        capacity is! int ||
        capacity < 1) {
      throw const FormatException('Data shift tidak valid.');
    }
    return ShiftModel(
      id: id,
      organizationId: organizationId,
      name: name,
      startTime: startTime,
      endTime: endTime,
      capacity: capacity,
      isActive: isActive,
      createdAt: _date(json['createdAt']),
      updatedAt: _date(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'organizationId': organizationId,
    'name': name,
    'startTime': startTime,
    'endTime': endTime,
    'capacity': capacity,
    'isActive': isActive,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };
}

DateTime? _date(Object? value) {
  if (value == null) return null;
  if (value is! String) {
    throw const FormatException('Tanggal shift tidak valid.');
  }
  return DateTime.tryParse(value) ??
      (throw const FormatException('Tanggal shift tidak valid.'));
}
