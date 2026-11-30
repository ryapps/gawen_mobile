sealed class MyScheduleEvent {
  const MyScheduleEvent();
}

sealed class MyScheduleLoadEvent extends MyScheduleEvent {
  const MyScheduleLoadEvent();

  String? get startDate;
  String? get endDate;
}

final class MyScheduleLoadRequested extends MyScheduleLoadEvent {
  const MyScheduleLoadRequested({
    required this.startDate,
    required this.endDate,
  });

  @override
  final String startDate;

  @override
  final String endDate;
}

final class MyScheduleRefreshRequested extends MyScheduleLoadEvent {
  const MyScheduleRefreshRequested();

  @override
  String? get startDate => null;

  @override
  String? get endDate => null;
}

final class MyScheduleDateRangeChanged extends MyScheduleLoadEvent {
  const MyScheduleDateRangeChanged({
    required this.startDate,
    required this.endDate,
  });

  @override
  final String startDate;

  @override
  final String endDate;
}

final class MyScheduleDetailRequested extends MyScheduleEvent {
  const MyScheduleDetailRequested(this.scheduleId);

  final String scheduleId;
}
