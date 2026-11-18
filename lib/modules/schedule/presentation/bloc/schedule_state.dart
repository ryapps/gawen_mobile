import '../../domain/entities/schedule_entity.dart';
import '../../domain/entities/schedule_employee_entity.dart';

enum ScheduleLoadStatus { initial, loading, loaded, failure }

enum ScheduleDetailStatus { initial, loading, loaded, failure }

enum ScheduleOperationStatus { idle, submitting, success, failure }

class ScheduleState {
  const ScheduleState({
    this.loadStatus = ScheduleLoadStatus.initial,
    this.detailStatus = ScheduleDetailStatus.initial,
    this.operationStatus = ScheduleOperationStatus.idle,
    this.schedules = const [],
    this.pagination,
    this.selectedSchedule,
    this.unscheduledEmployees = const [],
    this.message,
    this.operationMessage,
    this.capacitySummaries = const [],
  });

  final ScheduleLoadStatus loadStatus;
  final ScheduleDetailStatus detailStatus;
  final ScheduleOperationStatus operationStatus;
  final List<ScheduleEntity> schedules;
  final SchedulePagination? pagination;
  final ScheduleEntity? selectedSchedule;
  final List<ScheduleEmployeeEntity> unscheduledEmployees;
  final String? message;
  final String? operationMessage;
  final List<ScheduleCapacitySummary> capacitySummaries;

  ScheduleState copyWith({
    ScheduleLoadStatus? loadStatus,
    ScheduleDetailStatus? detailStatus,
    ScheduleOperationStatus? operationStatus,
    List<ScheduleEntity>? schedules,
    SchedulePagination? pagination,
    ScheduleEntity? selectedSchedule,
    List<ScheduleEmployeeEntity>? unscheduledEmployees,
    String? message,
    String? operationMessage,
    bool clearSelectedSchedule = false,
    bool clearPagination = false,
    bool clearMessage = false,
    bool clearOperationMessage = false,
    List<ScheduleCapacitySummary>? capacitySummaries,
  }) => ScheduleState(
    loadStatus: loadStatus ?? this.loadStatus,
    detailStatus: detailStatus ?? this.detailStatus,
    operationStatus: operationStatus ?? this.operationStatus,
    schedules: schedules ?? this.schedules,
    pagination: clearPagination ? null : pagination ?? this.pagination,
    selectedSchedule: clearSelectedSchedule
        ? null
        : selectedSchedule ?? this.selectedSchedule,
    unscheduledEmployees: unscheduledEmployees ?? this.unscheduledEmployees,
    message: clearMessage ? null : message ?? this.message,
    operationMessage: clearOperationMessage
        ? null
        : operationMessage ?? this.operationMessage,
    capacitySummaries: capacitySummaries ?? this.capacitySummaries,
  );
}
