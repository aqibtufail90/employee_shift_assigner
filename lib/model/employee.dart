import 'package:hive/hive.dart';

part 'employee.g.dart';

@HiveType(typeId: 0)
class Employee extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String firstName;

  @HiveField(2)
  late String lastName;

  @HiveField(3)
  late String role;

  @HiveField(4)
  late String colorHex;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  String? phone;

  @HiveField(7)
  bool isActive;

  Employee({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.colorHex,
    required this.createdAt,
    this.phone,
    this.isActive = true,
  });

  String get fullName => '$firstName $lastName';

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l';
  }
}
