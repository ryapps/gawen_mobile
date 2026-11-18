import '../../domain/entities/schedule_employee_entity.dart';

class ScheduleEmployeeModel extends ScheduleEmployeeEntity {
  const ScheduleEmployeeModel({
    required super.id,
    required super.name,
    super.userId,
    super.photoProfile,
    super.position,
    super.email,
    super.phone,
  });

  factory ScheduleEmployeeModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! String || name is! String) {
      throw const FormatException('Data employee pada jadwal tidak valid.');
    }

    return ScheduleEmployeeModel(
      id: id,
      name: name,
      userId: _nullableString(json, 'userId'),
      photoProfile: _nullableString(json, 'photoProfile'),
      position: _nullableString(json, 'position'),
      email: _nullableString(json, 'email'),
      phone: _nullableString(json, 'phone'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'name': name,
    'photoProfile': photoProfile,
    'position': position,
    'email': email,
    'phone': phone,
  };
}

String? _nullableString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value != null && value is! String) {
    throw FormatException('Data employee pada jadwal ($key) tidak valid.');
  }
  return value as String?;
}
