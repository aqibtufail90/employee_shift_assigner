import 'package:hive/hive.dart';

part 'shift.g.dart';

@HiveType(typeId: 1)
class Shift extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String employeeId;

  @HiveField(2)
  late DateTime date;

  @HiveField(3)
  late String shiftType;

  @HiveField(4)
  late String startTime;

  @HiveField(5)
  late String endTime;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  late DateTime createdAt;

  Shift({
    required this.id,
    required this.employeeId,
    required this.date,
    required this.shiftType,
    required this.startTime,
    required this.endTime,
    this.notes,
    required this.createdAt,
  });

  String get timeRange => '$startTime – $endTime';

  int get durationHours {
    final start = _parseTime(startTime);
    final end = _parseTime(endTime);
    if (end == null || start == null) return 0;
    final diff = end.difference(start);
    return diff.inHours;
  }

  DateTime? _parseTime(String time) {
    try {
      final parts = time.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1].split(' ')[0]);
      final isPm = time.toLowerCase().contains('pm');
      final hour = isPm && h != 12 ? h + 12 : (!isPm && h == 12 ? 0 : h);
      return DateTime(2000, 1, 1, hour, m);
    } catch (_) {
      return null;
    }
  }
}
