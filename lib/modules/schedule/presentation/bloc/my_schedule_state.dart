import '../../domain/entities/my_schedule_entity.dart';

enum MyScheduleLoadStatus { initial, loading, loaded, empty, error }

enum MyScheduleDetailStatus { initial, loading, loaded, error }

class MyScheduleState {
  const MyScheduleState({
    this.loadStatus = MyScheduleLoadStatus.initial,
    this.detailStatus = MyScheduleDetailStatus.initial,
    this.schedules = const [],
    this.startDate,
    this.endDate,
    this.selectedSchedule,
    this.loadMessage,
    this.detailMessage,
    this.isRefreshing = false,
  });

  final MyScheduleLoadStatus loadStatus;
  final MyScheduleDetailStatus detailStatus;
  final List<MyScheduleEntity> schedules;
  final String? startDate;
  final String? endDate;
  final MyScheduleEntity? selectedSchedule;
  final String? loadMessage;
  final String? detailMessage;
  final bool isRefreshing;

  MyScheduleState copyWith({
    MyScheduleLoadStatus? loadStatus,
    MyScheduleDetailStatus? detailStatus,
    List<MyScheduleEntity>? schedules,
    String? startDate,
    String? endDate,
    MyScheduleEntity? selectedSchedule,
    String? loadMessage,
    String? detailMessage,
    bool? isRefreshing,
    bool clearSchedules = false,
    bool clearSelectedSchedule = false,
    bool clearLoadMessage = false,
    bool clearDetailMessage = false,
  }) => MyScheduleState(
    loadStatus: loadStatus ?? this.loadStatus,
    detailStatus: detailStatus ?? this.detailStatus,
    schedules: clearSchedules ? const [] : schedules ?? this.schedules,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    selectedSchedule: clearSelectedSchedule
        ? null
        : selectedSchedule ?? this.selectedSchedule,
    loadMessage: clearLoadMessage ? null : loadMessage ?? this.loadMessage,
    detailMessage: clearDetailMessage
        ? null
        : detailMessage ?? this.detailMessage,
    isRefreshing: isRefreshing ?? this.isRefreshing,
  );
}
