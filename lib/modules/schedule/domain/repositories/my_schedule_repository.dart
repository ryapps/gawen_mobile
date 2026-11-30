import '../entities/my_schedule_entity.dart';
import '../entities/schedule_entity.dart';

typedef MyScheduleCollection = ({
  List<MyScheduleEntity> schedules,
  List<ScheduleCapacitySummary> capacitySummaries,
});

abstract interface class MyScheduleRepository {
  Future<MyScheduleCollection> getMySchedules({
    required String startDate,
    required String endDate,
  });

  Future<MyScheduleEntity> getMyScheduleDetail(String scheduleId);
}
