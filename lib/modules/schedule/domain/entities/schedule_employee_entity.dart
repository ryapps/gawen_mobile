class ScheduleEmployeeEntity {
  const ScheduleEmployeeEntity({
    required this.id,
    required this.name,
    this.userId,
    this.photoProfile,
    this.position,
    this.email,
    this.phone,
  });

  final String id;
  final String? userId;
  final String name;
  final String? photoProfile;
  final String? position;
  final String? email;
  final String? phone;
}
