import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../data/shift_repository.dart';
import '../../domain/entities/shift_entity.dart';
import 'shift_event.dart';
import 'shift_state.dart';

export 'shift_event.dart';
export 'shift_state.dart';

class ShiftBloc extends Bloc<ShiftEvent, ShiftState> {
  ShiftBloc(this._repository) : super(const ShiftState()) {
    on<ShiftsRequested>(_load);
    on<ShiftCreated>(_create);
    on<ShiftUpdated>(_update);
    on<ShiftDeleted>(_delete);
    on<ShiftStatusToggled>(_toggle);
  }

  final ShiftRepository _repository;

  Future<void> _load(ShiftsRequested event, Emitter<ShiftState> emit) async {
    emit(
      state.copyWith(listStatus: ShiftListStatus.loading, clearMessage: true),
    );
    try {
      final shifts = await _repository.getShifts(
        organizationId: event.organizationId,
      );
      emit(
        state.copyWith(
          listStatus: ShiftListStatus.ready,
          shifts: shifts,
          clearMessage: true,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          listStatus: ShiftListStatus.failure,
          message: error.message,
        ),
      );
    }
  }

  Future<void> _create(ShiftCreated event, Emitter<ShiftState> emit) async {
    emit(
      state.copyWith(
        mutation: ShiftMutation.creating,
        clearMutationMessage: true,
      ),
    );
    try {
      final shift = await _repository.createShift(
        organizationId: event.organizationId,
        name: event.name,
        startTime: event.startTime,
        endTime: event.endTime,
        capacity: event.capacity,
      );
      emit(
        state.copyWith(
          shifts: [...state.shifts, shift],
          mutation: ShiftMutation.idle,
          mutationMessage: 'Shift berhasil ditambahkan.',
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          mutation: ShiftMutation.idle,
          mutationMessage: error.message,
        ),
      );
    }
  }

  Future<void> _update(ShiftUpdated event, Emitter<ShiftState> emit) async {
    await _mutate(
      emit,
      mutation: ShiftMutation.updating,
      successMessage: 'Shift berhasil diperbarui.',
      action: () => _repository.updateShift(
        organizationId: event.organizationId,
        shiftId: event.shiftId,
        name: event.name,
        startTime: event.startTime,
        endTime: event.endTime,
        isActive: event.isActive,
        capacity: event.capacity,
      ),
    );
  }

  Future<void> _toggle(
    ShiftStatusToggled event,
    Emitter<ShiftState> emit,
  ) async {
    await _mutate(
      emit,
      mutation: ShiftMutation.toggling,
      successMessage: event.shift.isActive
          ? 'Shift dinonaktifkan.'
          : 'Shift diaktifkan.',
      action: () => _repository.updateShift(
        organizationId: event.organizationId,
        shiftId: event.shift.id,
        isActive: !event.shift.isActive,
      ),
    );
  }

  Future<void> _delete(ShiftDeleted event, Emitter<ShiftState> emit) async {
    emit(state.copyWith(mutation: ShiftMutation.deleting));
    try {
      await _repository.deleteShift(
        organizationId: event.organizationId,
        shiftId: event.shiftId,
      );
      emit(
        state.copyWith(
          shifts: state.shifts
              .where((shift) => shift.id != event.shiftId)
              .toList(growable: false),
          mutation: ShiftMutation.idle,
          mutationMessage: 'Shift berhasil dihapus.',
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          mutation: ShiftMutation.idle,
          mutationMessage: error.message,
        ),
      );
    }
  }

  Future<void> _mutate(
    Emitter<ShiftState> emit, {
    required ShiftMutation mutation,
    required String successMessage,
    required Future<ShiftEntity> Function() action,
  }) async {
    emit(state.copyWith(mutation: mutation, clearMutationMessage: true));
    try {
      final updated = await action();
      emit(
        state.copyWith(
          shifts: state.shifts
              .map((shift) => shift.id == updated.id ? updated : shift)
              .toList(growable: false),
          mutation: ShiftMutation.idle,
          mutationMessage: successMessage,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          mutation: ShiftMutation.idle,
          mutationMessage: error.message,
        ),
      );
    }
  }
}
