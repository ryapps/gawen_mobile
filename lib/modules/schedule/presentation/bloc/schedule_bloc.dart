import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../data/schedule_repository.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

export 'schedule_event.dart';
export 'schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  ScheduleBloc(this._repository) : super(const ScheduleState()) {
    on<ScheduleLoadRequested>(_load);
    on<ScheduleDetailRequested>(_detail);
    on<ScheduleCreateRequested>(_create);
    on<EmployeeAssignmentRequested>(_create);
    on<ScheduleBulkCreateRequested>(_bulkCreate);
    on<ScheduleUpdateRequested>(_update);
    on<ScheduleBulkUpdateRequested>(_bulkUpdate);
    on<ScheduleDeleteRequested>(_delete);
    on<ScheduleBulkDeleteRequested>(_bulkDelete);
    on<UnscheduledEmployeesRequested>(_loadUnscheduled);
    on<MyScheduleLoadRequested>(_loadMine);
    on<MyScheduleDetailRequested>(_detailMine);
    on<ScheduleStateResetRequested>((event, emit) {
      emit(const ScheduleState());
    });
  }

  final ScheduleRepository _repository;

  Future<void> _load(
    ScheduleLoadRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.loadStatus == ScheduleLoadStatus.loading) return;
    emit(
      state.copyWith(
        loadStatus: ScheduleLoadStatus.loading,
        clearMessage: true,
      ),
    );
    try {
      final result = await _repository.getSchedules(
        startDate: event.startDate,
        endDate: event.endDate,
        employeeId: event.employeeId,
        shiftId: event.shiftId,
        page: event.page,
        limit: event.limit,
      );
      emit(
        state.copyWith(
          loadStatus: ScheduleLoadStatus.loaded,
          schedules: result.schedules,
          pagination: result.pagination,
          capacitySummaries: result.capacitySummaries,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          loadStatus: ScheduleLoadStatus.failure,
          message: error.message,
        ),
      );
    }
  }

  Future<void> _detail(
    ScheduleDetailRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.detailStatus == ScheduleDetailStatus.loading) return;
    emit(
      state.copyWith(
        detailStatus: ScheduleDetailStatus.loading,
        clearSelectedSchedule: true,
        clearMessage: true,
      ),
    );
    try {
      final schedule = await _repository.getSchedule(event.assignmentId);
      emit(
        state.copyWith(
          detailStatus: ScheduleDetailStatus.loaded,
          selectedSchedule: schedule,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          detailStatus: ScheduleDetailStatus.failure,
          message: error.message,
        ),
      );
    }
  }

  Future<void> _create(
    ScheduleCreateRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.operationStatus == ScheduleOperationStatus.submitting) return;
    await _runOperation(
      emit,
      () => _repository.createSchedule(
        employeeId: event.employeeId,
        shiftId: event.shiftId,
        workDate: event.workDate,
        status: event.status,
        notes: event.notes,
      ),
      'Jadwal berhasil dibuat.',
    );
  }

  Future<void> _bulkCreate(
    ScheduleBulkCreateRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.operationStatus == ScheduleOperationStatus.submitting) return;
    await _runOperation(
      emit,
      () => _repository.createBulkSchedules(
        employeeIds: event.employeeIds,
        shiftId: event.shiftId,
        workDate: event.workDate,
        status: event.status,
        notes: event.notes,
      ),
      'Jadwal berhasil dibuat.',
    );
  }

  Future<void> _update(
    ScheduleUpdateRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.operationStatus == ScheduleOperationStatus.submitting) return;
    await _runOperation(
      emit,
      () => _repository.updateSchedule(
        assignmentId: event.assignmentId,
        employeeId: event.employeeId,
        shiftId: event.shiftId,
        workDate: event.workDate,
        status: event.status,
        notes: event.notes,
        notesProvided: event.notesProvided,
      ),
      'Jadwal berhasil diperbarui.',
    );
  }

  Future<void> _bulkUpdate(
    ScheduleBulkUpdateRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.operationStatus == ScheduleOperationStatus.submitting) return;
    await _runOperation(
      emit,
      () => _repository.updateBulkSchedules(
        assignmentIds: event.assignmentIds,
        employeeIds: event.employeeIds,
        shiftId: event.shiftId,
        workDate: event.workDate,
        status: event.status,
        notes: event.notes,
      ),
      'Jadwal berhasil diperbarui.',
    );
  }

  Future<void> _delete(
    ScheduleDeleteRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.operationStatus == ScheduleOperationStatus.submitting) return;
    await _runOperation(
      emit,
      () => _repository.deleteSchedule(event.assignmentId),
      'Jadwal berhasil dihapus.',
    );
  }

  Future<void> _bulkDelete(
    ScheduleBulkDeleteRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.operationStatus == ScheduleOperationStatus.submitting) return;
    await _runOperation(
      emit,
      () => _repository.deleteBulkSchedules(event.assignmentIds),
      'Semua jadwal pada shift berhasil dihapus.',
    );
  }

  Future<void> _loadUnscheduled(
    UnscheduledEmployeesRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    try {
      final employees = await _repository.getUnscheduledEmployees(
        event.workDate,
      );
      emit(state.copyWith(unscheduledEmployees: employees));
    } on ApiFailure catch (error) {
      emit(state.copyWith(message: error.message));
    }
  }

  Future<void> _loadMine(
    MyScheduleLoadRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.loadStatus == ScheduleLoadStatus.loading) return;
    emit(
      state.copyWith(
        loadStatus: ScheduleLoadStatus.loading,
        clearMessage: true,
      ),
    );
    try {
      final schedules = await _repository.getMySchedules(
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(
        state.copyWith(
          loadStatus: ScheduleLoadStatus.loaded,
          schedules: schedules.schedules,
          capacitySummaries: schedules.capacitySummaries,
          clearPagination: true,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          loadStatus: ScheduleLoadStatus.failure,
          message: error.message,
        ),
      );
    }
  }

  Future<void> _detailMine(
    MyScheduleDetailRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.detailStatus == ScheduleDetailStatus.loading) return;
    emit(
      state.copyWith(
        detailStatus: ScheduleDetailStatus.loading,
        clearSelectedSchedule: true,
        clearMessage: true,
      ),
    );
    try {
      final schedule = await _repository.getMySchedule(event.assignmentId);
      emit(
        state.copyWith(
          detailStatus: ScheduleDetailStatus.loaded,
          selectedSchedule: schedule,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          detailStatus: ScheduleDetailStatus.failure,
          message: error.message,
        ),
      );
    }
  }

  Future<void> _runOperation<T>(
    Emitter<ScheduleState> emit,
    Future<T> Function() operation,
    String successMessage,
  ) async {
    emit(
      state.copyWith(
        operationStatus: ScheduleOperationStatus.submitting,
        clearOperationMessage: true,
      ),
    );
    try {
      await operation();
      emit(
        state.copyWith(
          operationStatus: ScheduleOperationStatus.success,
          operationMessage: successMessage,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          operationStatus: ScheduleOperationStatus.failure,
          operationMessage: error.message,
        ),
      );
    }
  }
}
