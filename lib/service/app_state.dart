import 'package:flutter/foundation.dart';
import 'package:shiftsync/model/employee.dart';
import 'package:shiftsync/model/shift.dart';
import 'package:shiftsync/service/hive_service.dart';

class AppState extends ChangeNotifier {
  List<Employee> _employees = [];
  List<Shift> _shifts = [];
  DateTime _selectedWeekStart = HiveService.getWeekStart();
  bool _isDarkMode = true;
  String _businessName = 'ShiftSync';

  // ──── Getters ────
  List<Employee> get employees => _employees;
  List<Shift> get shifts => _shifts;
  DateTime get selectedWeekStart => _selectedWeekStart;
  bool get isDarkMode => _isDarkMode;
  String get businessName => _businessName;

  List<Shift> get weekShifts =>
      HiveService.getShiftsForWeek(_selectedWeekStart);
  List<Shift> get todayShifts => HiveService.getShiftsForDay(DateTime.now());

  AppState() {
    _loadData();
  }

  void _loadData() {
    _employees = HiveService.getAllEmployees();
    _shifts = HiveService.getAllShifts();
    _isDarkMode = HiveService.isDarkMode;
    _businessName = HiveService.businessName;
  }

  void refresh() {
    _loadData();
    notifyListeners();
  }

  // ──── Employee Operations ────
  Future<void> addEmployee(Employee emp) async {
    await HiveService.addEmployee(emp);
    refresh();
  }

  Future<void> updateEmployee(Employee emp) async {
    await HiveService.updateEmployee(emp);
    refresh();
  }

  Future<void> deleteEmployee(String id) async {
    await HiveService.deleteEmployee(id);
    refresh();
  }

  Employee? getEmployeeById(String id) => HiveService.getEmployee(id);

  // ──── Shift Operations ────
  Future<void> addShift(Shift shift) async {
    await HiveService.addShift(shift);
    refresh();
  }

  Future<void> updateShift(Shift shift) async {
    await HiveService.updateShift(shift);
    refresh();
  }

  Future<void> deleteShift(String id) async {
    await HiveService.deleteShift(id);
    refresh();
  }

  List<Shift> getShiftsForDay(DateTime day) => HiveService.getShiftsForDay(day);
  List<Shift> getShiftsForEmployee(String id) =>
      HiveService.getShiftsForEmployee(id);

  // ──── Week Navigation ────
  void goToNextWeek() {
    _selectedWeekStart = _selectedWeekStart.add(const Duration(days: 7));
    notifyListeners();
  }

  void goToPreviousWeek() {
    _selectedWeekStart = _selectedWeekStart.subtract(const Duration(days: 7));
    notifyListeners();
  }

  void goToCurrentWeek() {
    _selectedWeekStart = HiveService.getWeekStart();
    notifyListeners();
  }

  // ──── Settings ────
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    HiveService.isDarkMode = _isDarkMode;
    notifyListeners();
  }

  void updateBusinessName(String name) {
    _businessName = name;
    HiveService.businessName = name;
    notifyListeners();
  }

  // ──── Stats ────
  int get totalActiveEmployees => _employees.length;
  int get todayShiftCount => todayShifts.length;
  int get weekShiftCount => weekShifts.length;
  Map<String, int> get shiftTypeBreakdown =>
      HiveService.getShiftTypeBreakdown(_selectedWeekStart);
  Map<String, int> get dailyCounts =>
      HiveService.getDailyShiftCounts(_selectedWeekStart);
}
