import '../../../shift/data/models/shift_model.dart';
import '../../domain/entities/schedule_entity.dart';
import 'schedule_employee_model.dart';

class ScheduleModel extends ScheduleEntity {
  const ScheduleModel({
    required super.id,
    required super.organizationId,
    required super.employeeId,
    required super.shiftId,
    required super.workDate,
    required super.startTime,
    required super.endTime,
    required super.startsAt,
    required super.endsAt,
    required super.status,
    required super.employee,
    super.shift,
    super.notes,
    super.createdAt,
    super.updatedAt,
    super.capacitySummary,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final organizationId = json['organizationId'];
    final employeeId = json['employeeId'];
    final shiftId = _nullableString(json, 'shiftId');
    final workDate = _date(json['workDate'], 'Tanggal kerja');
    final startTime = json['startTime'];
    final endTime = json['endTime'];
    final startsAt = _date(json['startsAt'], 'Waktu mulai');
    final endsAt = _date(json['endsAt'], 'Waktu selesai');
    final status = _status(json['status']);
    final employee = json['employee'];
    final shift = json['shift'];
    final capacitySummary = json['capacitySummary'];

    if (id is! String ||
        organizationId is! String ||
        employeeId is! String ||
        startTime is! String ||
        endTime is! String ||
        employee is! Map<String, dynamic> ||
        (shift != null && shift is! Map<String, dynamic>)) {
      throw const FormatException('Data jadwal tidak valid.');
    }

    final shiftJson = shift as Map<String, dynamic>?;

    return ScheduleModel(
      id: id,
      organizationId: organizationId,
      employeeId: employeeId,
      shiftId: shiftId,
      workDate: workDate,
      startTime: startTime,
      endTime: endTime,
      startsAt: startsAt,
      endsAt: endsAt,
      status: status,
      employee: ScheduleEmployeeModel.fromJson(employee),
      shift: shift == null
          ? null
          : ShiftModel.fromJson({
              ...shiftJson!,
              'organizationId': shiftJson['organizationId'] ?? organizationId,
            }),
      notes: _nullableString(json, 'notes'),
      capacitySummary: capacitySummary == null
          ? null
          : ScheduleCapacitySummaryModel.fromJson(capacitySummary),
      createdAt: _nullableDate(json['createdAt'], 'Tanggal dibuat'),
      updatedAt: _nullableDate(json['updatedAt'], 'Tanggal diperbarui'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'organizationId': organizationId,
    'employeeId': employeeId,
    'shiftId': shiftId,
    'workDate': workDate.toIso8601String().substring(0, 10),
    'startTime': startTime,
    'endTime': endTime,
    'startsAt': startsAt.toIso8601String(),
    'endsAt': endsAt.toIso8601String(),
    'status': _statusToApi(status),
    'notes': notes,
    'employee': (employee as ScheduleEmployeeModel).toJson(),
    if (shift != null)
      'shift': {
        'id': shift!.id,
        'organizationId': shift!.organizationId,
        'name': shift!.name,
        'startTime': shift!.startTime,
        'endTime': shift!.endTime,
        'capacity': shift!.capacity,
        'isActive': shift!.isActive,
        if (shift!.createdAt != null)
          'createdAt': shift!.createdAt!.toIso8601String(),
        if (shift!.updatedAt != null)
          'updatedAt': shift!.updatedAt!.toIso8601String(),
      },
    if (capacitySummary != null)
      'capacitySummary': {
        'shiftId': capacitySummary!.shiftId,
        'workDate': capacitySummary!.workDate,
        'capacity': capacitySummary!.capacity,
        'filled': capacitySummary!.filled,
        'remaining': capacitySummary!.remaining,
        'isFull': capacitySummary!.isFull,
      },
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };
}

class ScheduleCapacitySummaryModel extends ScheduleCapacitySummary {
  const ScheduleCapacitySummaryModel({
    required super.shiftId,
    required super.workDate,
    required super.capacity,
    required super.filled,
    required super.remaining,
    required super.isFull,
  });

  factory ScheduleCapacitySummaryModel.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Ringkasan kapasitas jadwal tidak valid.');
    }
    final shiftId = value['shiftId'];
    final workDate = value['workDate'];
    final capacity = value['capacity'];
    final filled = value['filled'];
    final remaining = value['remaining'];
    final isFull = value['isFull'];
    if (shiftId is! String ||
        workDate is! String ||
        capacity is! int ||
        filled is! int ||
        remaining is! int ||
        isFull is! bool) {
      throw const FormatException('Ringkasan kapasitas jadwal tidak valid.');
    }
    return ScheduleCapacitySummaryModel(
      shiftId: shiftId,
      workDate: workDate,
      capacity: capacity,
      filled: filled,
      remaining: remaining,
      isFull: isFull,
    );
  }
}

ScheduleStatus _status(Object? value) => switch (value) {
  'DRAFT' => ScheduleStatus.draft,
  'PUBLISHED' => ScheduleStatus.published,
  'CANCELLED' => ScheduleStatus.cancelled,
  _ => throw const FormatException('Status jadwal tidak valid.'),
};

String _statusToApi(ScheduleStatus status) => switch (status) {
  ScheduleStatus.draft => 'DRAFT',
  ScheduleStatus.published => 'PUBLISHED',
  ScheduleStatus.cancelled => 'CANCELLED',
};

String? _nullableString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value != null && value is! String) {
    throw FormatException('Data jadwal ($key) tidak valid.');
  }
  return value as String?;
}

DateTime _date(Object? value, String label) {
  if (value is! String) {
    throw FormatException('$label jadwal tidak valid.');
  }
  return DateTime.tryParse(value) ??
      (throw FormatException('$label jadwal tidak valid.'));
}

DateTime? _nullableDate(Object? value, String label) {
  if (value == null) return null;
  return _date(value, label);
}
