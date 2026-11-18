import '../../domain/entities/shift_entity.dart';

sealed class ShiftEvent {
  const ShiftEvent();
}

final class ShiftsRequested extends ShiftEvent {
  const ShiftsRequested(this.organizationId);

  final String organizationId;
}

final class ShiftCreated extends ShiftEvent {
  const ShiftCreated({
    required this.organizationId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.capacity,
  });

  final String organizationId;
  final String name;
  final String startTime;
  final String endTime;
  final int capacity;
}

final class ShiftUpdated extends ShiftEvent {
  const ShiftUpdated({
    required this.organizationId,
    required this.shiftId,
    this.name,
    this.startTime,
    this.endTime,
    this.isActive,
    this.capacity,
  });

  final String organizationId;
  final String shiftId;
  final String? name;
  final String? startTime;
  final String? endTime;
  final bool? isActive;
  final int? capacity;
}

final class ShiftDeleted extends ShiftEvent {
  const ShiftDeleted({required this.organizationId, required this.shiftId});

  final String organizationId;
  final String shiftId;
}

final class ShiftStatusToggled extends ShiftEvent {
  const ShiftStatusToggled({required this.organizationId, required this.shift});

  final String organizationId;
  final ShiftEntity shift;
}
