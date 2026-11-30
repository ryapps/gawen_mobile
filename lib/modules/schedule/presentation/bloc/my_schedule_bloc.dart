import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/repositories/my_schedule_repository.dart';
import 'my_schedule_event.dart';
import 'my_schedule_state.dart';

export 'my_schedule_event.dart';
export 'my_schedule_state.dart';

class MyScheduleBloc extends Bloc<MyScheduleEvent, MyScheduleState> {
  MyScheduleBloc(this._repository) : super(const MyScheduleState()) {
    on<MyScheduleLoadEvent>(_load);
    on<MyScheduleDetailRequested>(_loadDetail);
  }

  final MyScheduleRepository _repository;
  int _loadRequestId = 0;
  int _detailRequestId = 0;

  Future<void> _load(
    MyScheduleLoadEvent event,
    Emitter<MyScheduleState> emit,
  ) async {
    final requestId = ++_loadRequestId;
    final isRefresh = event is MyScheduleRefreshRequested;
    final startDate = event.startDate ?? state.startDate;
    final endDate = event.endDate ?? state.endDate;

    if (startDate == null || endDate == null) {
      emit(
        state.copyWith(
          loadStatus: MyScheduleLoadStatus.error,
          loadMessage: 'Rentang tanggal jadwal belum ditentukan.',
          isRefreshing: false,
        ),
      );
      return;
    }

    final validationMessage = _validateDateRange(startDate, endDate);
    if (validationMessage != null) {
      emit(
        state.copyWith(
          loadStatus: MyScheduleLoadStatus.error,
          loadMessage: validationMessage,
          isRefreshing: false,
        ),
      );
      return;
    }

    final sameRange = state.startDate == startDate && state.endDate == endDate;
    final preserveSchedules = isRefresh && sameRange;
    emit(
      state.copyWith(
        loadStatus: preserveSchedules && state.schedules.isNotEmpty
            ? state.loadStatus
            : MyScheduleLoadStatus.loading,
        startDate: startDate,
        endDate: endDate,
        clearSchedules: !preserveSchedules,
        clearLoadMessage: true,
        isRefreshing: preserveSchedules,
      ),
    );

    try {
      final result = await _repository.getMySchedules(
        startDate: startDate,
        endDate: endDate,
      );
      if (requestId != _loadRequestId || emit.isDone) return;
      emit(
        state.copyWith(
          loadStatus: result.schedules.isEmpty
              ? MyScheduleLoadStatus.empty
              : MyScheduleLoadStatus.loaded,
          schedules: result.schedules,
          clearLoadMessage: true,
          isRefreshing: false,
        ),
      );
    } on ApiFailure catch (error) {
      if (requestId != _loadRequestId || emit.isDone) return;
      emit(
        state.copyWith(
          loadStatus: MyScheduleLoadStatus.error,
          loadMessage: error.message,
          isRefreshing: false,
        ),
      );
    }
  }

  Future<void> _loadDetail(
    MyScheduleDetailRequested event,
    Emitter<MyScheduleState> emit,
  ) async {
    final requestId = ++_detailRequestId;
    emit(
      state.copyWith(
        detailStatus: MyScheduleDetailStatus.loading,
        clearSelectedSchedule: true,
        clearDetailMessage: true,
      ),
    );
    try {
      final schedule = await _repository.getMyScheduleDetail(event.scheduleId);
      if (requestId != _detailRequestId || emit.isDone) return;
      emit(
        state.copyWith(
          detailStatus: MyScheduleDetailStatus.loaded,
          selectedSchedule: schedule,
        ),
      );
    } on ApiFailure catch (error) {
      if (requestId != _detailRequestId || emit.isDone) return;
      emit(
        state.copyWith(
          detailStatus: MyScheduleDetailStatus.error,
          detailMessage: error.message,
        ),
      );
    }
  }

  String? _validateDateRange(String startDate, String endDate) {
    if (!_isCalendarDate(startDate) || !_isCalendarDate(endDate)) {
      return 'Format tanggal harus YYYY-MM-DD dan tanggal harus valid.';
    }
    if (startDate.compareTo(endDate) > 0) {
      return 'Tanggal awal tidak boleh lebih dari tanggal akhir.';
    }
    return null;
  }

  bool _isCalendarDate(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return false;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day;
  }
}
