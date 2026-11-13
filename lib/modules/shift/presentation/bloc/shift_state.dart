import '../../domain/entities/shift_entity.dart';

enum ShiftListStatus { initial, loading, ready, failure }

enum ShiftMutation { idle, creating, updating, deleting, toggling }

class ShiftState {
  const ShiftState({
    this.listStatus = ShiftListStatus.initial,
    this.shifts = const [],
    this.message,
    this.mutation = ShiftMutation.idle,
    this.mutationMessage,
  });

  final ShiftListStatus listStatus;
  final List<ShiftEntity> shifts;
  final String? message;
  final ShiftMutation mutation;
  final String? mutationMessage;

  bool get isMutating => mutation != ShiftMutation.idle;

  ShiftState copyWith({
    ShiftListStatus? listStatus,
    List<ShiftEntity>? shifts,
    String? message,
    ShiftMutation? mutation,
    String? mutationMessage,
    bool clearMessage = false,
    bool clearMutationMessage = false,
  }) => ShiftState(
    listStatus: listStatus ?? this.listStatus,
    shifts: shifts ?? this.shifts,
    message: clearMessage ? null : message ?? this.message,
    mutation: mutation ?? this.mutation,
    mutationMessage: clearMutationMessage
        ? null
        : mutationMessage ?? this.mutationMessage,
  );
}
