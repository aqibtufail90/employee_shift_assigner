import 'package:hive_flutter/hive_flutter.dart';
import 'package:shiftsync/model/employee.dart';
import 'package:shiftsync/model/shift.dart';

class HiveService {
  static const String _employeeBoxName = 'employees';
  static const String _shiftBoxName = 'shifts';
  static const String _settingsBoxName = 'settings';

  static Box<Employee>? _employeeBox;
  static Box<Shift>? _shiftBox;
  static Box? _settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(EmployeeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ShiftAdapter());
    }

    _employeeBox = await Hive.openBox<Employee>(_employeeBoxName);
    _shiftBox = await Hive.openBox<Shift>(_shiftBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  // ──── EMPLOYEE CRUD ────

  static Box<Employee> get employeeBox => _employeeBox!;
  static Box<Shift> get shiftBox => _shiftBox!;
  static Box get settingsBox => _settingsBox!;

  static List<Employee> getAllEmployees() {
    return _employeeBox!.values.where((e) => e.isActive).toList()
      ..sort((a, b) => a.firstName.compareTo(b.firstName));
  }

  static Future<void> addEmployee(Employee emp) async {
    await _employeeBox!.put(emp.id, emp);
  }

  static Future<void> updateEmployee(Employee emp) async {
    await emp.save();
  }

  static Future<void> deleteEmployee(String id) async {
    final emp = _employeeBox!.get(id);
    if (emp != null) {
      emp.isActive = false;
      await emp.save();
    }
  }

  static Employee? getEmployee(String id) {
    return _employeeBox!.get(id);
  }

  // ──── SHIFT CRUD ────

  static List<Shift> getAllShifts() {
    return _shiftBox!.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  static List<Shift> getShiftsForWeek(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 7));
    return _shiftBox!.values.where((s) {
      return s.date.isAfter(weekStart.subtract(const Duration(seconds: 1))) &&
          s.date.isBefore(weekEnd);
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  static List<Shift> getShiftsForDay(DateTime day) {
    return _shiftBox!.values.where((s) {
      return s.date.year == day.year &&
          s.date.month == day.month &&
          s.date.day == day.day;
    }).toList();
  }

  static List<Shift> getShiftsForEmployee(String employeeId) {
    return _shiftBox!.values.where((s) => s.employeeId == employeeId).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  static Future<void> addShift(Shift shift) async {
    await _shiftBox!.put(shift.id, shift);
  }

  static Future<void> updateShift(Shift shift) async {
    await shift.save();
  }

  static Future<void> deleteShift(String id) async {
    await _shiftBox!.delete(id);
  }

  static Shift? getShift(String id) {
    return _shiftBox!.get(id);
  }

  // ──── STATISTICS ────

  static int getTotalActiveEmployees() {
    return getAllEmployees().length;
  }

  static int getTodayShiftCount() {
    return getShiftsForDay(DateTime.now()).length;
  }

  static int getWeekShiftCount(DateTime weekStart) {
    return getShiftsForWeek(weekStart).length;
  }

  static Map<String, int> getShiftTypeBreakdown(DateTime weekStart) {
    final shifts = getShiftsForWeek(weekStart);
    final map = <String, int>{};
    for (final s in shifts) {
      map[s.shiftType] = (map[s.shiftType] ?? 0) + 1;
    }
    return map;
  }

  static Map<String, int> getDailyShiftCounts(DateTime weekStart) {
    final days = <String, int>{};
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final count = getShiftsForDay(day).length;
      days[dayNames[i]] = count;
    }
    return days;
  }

  // ──── SETTINGS ────

  static bool get isDarkMode =>
      _settingsBox!.get('isDarkMode', defaultValue: true) as bool;
  static set isDarkMode(bool v) => _settingsBox!.put('isDarkMode', v);

  static String get businessName =>
      _settingsBox!.get('businessName', defaultValue: 'My Business') as String;
  static set businessName(String v) => _settingsBox!.put('businessName', v);

  static DateTime getWeekStart() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return DateTime(monday.year, monday.month, monday.day);
  }
}
