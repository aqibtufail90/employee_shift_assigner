import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shiftsync/model/employee.dart';
import 'package:shiftsync/model/shift.dart';
import 'package:shiftsync/service/app_state.dart';
import 'package:shiftsync/utils/app_theme.dart';
import 'package:uuid/uuid.dart';
import '../utils/app_utils.dart';
import '../widgets/common_widgets.dart';

class _BP {
  static const double sm = 480;
  static const double md = 768;
  static const double lg = 1024;
}

class ShiftAllocatorScreen extends StatefulWidget {
  final AppState state;
  final DateTime? preselectedDate;

  const ShiftAllocatorScreen({
    super.key,
    required this.state,
    this.preselectedDate,
  });

  @override
  State<ShiftAllocatorScreen> createState() => _ShiftAllocatorScreenState();
}

class _ShiftAllocatorScreenState extends State<ShiftAllocatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesCtrl = TextEditingController();
  final _customStartCtrl = TextEditingController();
  final _customEndCtrl = TextEditingController();

  Employee? _selectedEmployee;
  DateTime _selectedDate = DateTime.now();
  String _selectedShiftType = 'Morning';
  bool _isSaving = false;
  bool _showPreview = false;

  @override
  void initState() {
    super.initState();
    if (widget.preselectedDate != null) {
      _selectedDate = widget.preselectedDate!;
    }
    _updateDefaultTimes();
  }

  void _updateDefaultTimes() {
    final times = AppUtils.shiftTimePairs[_selectedShiftType]!;
    _customStartCtrl.text = times[0];
    _customEndCtrl.text = times[1];
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _customStartCtrl.dispose();
    _customEndCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final employees = widget.state.employees;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= _BP.md;

    final hPad = width >= _BP.lg
        ? width * 0.1
        : width >= _BP.md
            ? 32.0
            : 20.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Assign Shift')),
      body: employees.isEmpty
          ? EmptyState(
              icon: Icons.people_outline_rounded,
              title: 'No staff yet',
              subtitle:
                  'Add employees in Staff Manager first before assigning shifts.',
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding:
                        EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
                    children: isWide
                        ? _buildWideLayout(context, isDark, employees, width)
                        : _buildNarrowLayout(context, isDark, employees),
                  ),
                ),
              ),
            ),
    );
  }

  /// Two-column layout for wide screens
  List<Widget> _buildWideLayout(BuildContext context, bool isDark,
      List<Employee> employees, double width) {
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column: employee + date + shift type
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildEmployeeSelector(context, isDark, employees),
                const SizedBox(height: 16),
                _buildDateSelector(context, isDark),
                const SizedBox(height: 16),
                _buildShiftTypeSelector(context, isDark),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Right column: timing + notes + preview
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _buildTimePicker(context, isDark),
                const SizedBox(height: 16),
                _buildNotes(context, isDark),
                if (_showPreview && _selectedEmployee != null) ...[
                  const SizedBox(height: 16),
                  _buildPreview(context, isDark),
                ],
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      _buildSubmitButton(context),
      const SizedBox(height: 40),
    ];
  }

  /// Single-column layout for narrow screens
  List<Widget> _buildNarrowLayout(
      BuildContext context, bool isDark, List<Employee> employees) {
    return [
      _buildEmployeeSelector(context, isDark, employees),
      const SizedBox(height: 20),
      _buildDateSelector(context, isDark),
      const SizedBox(height: 20),
      _buildShiftTypeSelector(context, isDark),
      const SizedBox(height: 20),
      _buildTimePicker(context, isDark),
      const SizedBox(height: 20),
      _buildNotes(context, isDark),
      const SizedBox(height: 20),
      if (_showPreview && _selectedEmployee != null) ...[
        _buildPreview(context, isDark),
        const SizedBox(height: 20),
      ],
      _buildSubmitButton(context),
      const SizedBox(height: 40),
    ];
  }

  Widget _buildEmployeeSelector(
      BuildContext context, bool isDark, List<Employee> employees) {
    final width = MediaQuery.of(context).size.width;
    // Employee avatar cards: adapt size to screen
    final cardWidth = width < _BP.sm ? 88.0 : 100.0;
    final avatarRadius = width < _BP.sm ? 18.0 : 22.0;

    return _SectionCard(
      title: 'Select Employee',
      icon: Icons.person_rounded,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedEmployee != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primary.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  EmployeeAvatar(
                    initials: _selectedEmployee!.initials,
                    colorHex: _selectedEmployee!.colorHex,
                    radius: avatarRadius,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedEmployee!.fullName,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 15),
                        ),
                        Text(
                          _selectedEmployee!.role,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _selectedEmployee = null),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ] else ...[
            SizedBox(
              height: width < _BP.sm ? 105 : 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: employees.length,
                itemBuilder: (_, i) {
                  final emp = employees[i];
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedEmployee = emp;
                      _showPreview = true;
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(10),
                      width: cardWidth,
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          EmployeeAvatar(
                            initials: emp.initials,
                            colorHex: emp.colorHex,
                            radius: avatarRadius,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            emp.firstName,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            emp.role,
                            style: GoogleFonts.dmSans(fontSize: 10),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildDateSelector(BuildContext context, bool isDark) {
    final weekDays = AppUtils.getWeekDays(widget.state.selectedWeekStart);

    return _SectionCard(
      title: 'Select Day',
      icon: Icons.calendar_today_rounded,
      isDark: isDark,
      child: Column(
        children: [
          Row(
            children: weekDays.map((day) {
              final isSelected = _selectedDate.year == day.year &&
                  _selectedDate.month == day.month &&
                  _selectedDate.day == day.day;
              final isToday = AppUtils.isToday(day);

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDate = day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primary
                          : isToday
                              ? AppTheme.primary.withOpacity(0.1)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primary
                            : isToday
                                ? AppTheme.primary.withOpacity(0.3)
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          AppUtils.formatDay(day).substring(0, 1),
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white70 : null,
                          ),
                        ),
                        Text(
                          AppUtils.formatDayNum(day),
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? AppTheme.primary
                                    : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _pickCustomDate(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.darkBorder : AppTheme.lightBorder)
                    .withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit_calendar_rounded,
                      size: 16, color: AppTheme.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Custom date: ${AppUtils.formatDate(_selectedDate)}',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildShiftTypeSelector(BuildContext context, bool isDark) {
    return _SectionCard(
      title: 'Shift Type',
      icon: Icons.schedule_rounded,
      isDark: isDark,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: AppUtils.shiftTypes.map((type) {
          final isSelected = _selectedShiftType == type;
          final color = AppUtils.shiftTypeColor(type);
          return GestureDetector(
            onTap: () => setState(() {
              _selectedShiftType = type;
              _updateDefaultTimes();
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color:
                    isSelected ? color.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? color
                      : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Text(
                type,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? color : null,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _buildTimePicker(BuildContext context, bool isDark) {
    return _SectionCard(
      title: 'Timing',
      icon: Icons.access_time_rounded,
      isDark: isDark,
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _customStartCtrl,
              decoration: const InputDecoration(
                labelText: 'Start (HH:MM)',
                prefixIcon: Icon(Icons.login_rounded, size: 16),
              ),
              keyboardType: TextInputType.datetime,
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '→',
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 18, color: AppTheme.primary),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: _customEndCtrl,
              decoration: const InputDecoration(
                labelText: 'End (HH:MM)',
                prefixIcon: Icon(Icons.logout_rounded, size: 16),
              ),
              keyboardType: TextInputType.datetime,
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildNotes(BuildContext context, bool isDark) {
    return _SectionCard(
      title: 'Notes (optional)',
      icon: Icons.notes_rounded,
      isDark: isDark,
      child: TextFormField(
        controller: _notesCtrl,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'Any special instructions…',
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    ).animate().fadeIn(delay: 250.ms);
  }

  Widget _buildPreview(BuildContext context, bool isDark) {
    final shiftColor = AppUtils.shiftTypeColor(_selectedShiftType);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: shiftColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: shiftColor.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.preview_rounded, size: 16, color: shiftColor),
              const SizedBox(width: 6),
              Text(
                'Preview',
                style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: shiftColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ShiftCard(
            employeeName: _selectedEmployee!.fullName,
            role: _selectedEmployee!.role,
            colorHex: _selectedEmployee!.colorHex,
            initials: _selectedEmployee!.initials,
            shiftType: _selectedShiftType,
            timeRange: '${_customStartCtrl.text} – ${_customEndCtrl.text}',
            notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildSubmitButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: GradientButton(
        label: _isSaving ? 'Saving…' : 'Assign Shift',
        icon: Icons.check_circle_outline_rounded,
        onTap: _isSaving ? () {} : _save,
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Future<void> _pickCustomDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedEmployee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an employee')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final shift = Shift(
      id: const Uuid().v4(),
      employeeId: _selectedEmployee!.id,
      date:
          DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
      shiftType: _selectedShiftType,
      startTime: _customStartCtrl.text.trim(),
      endTime: _customEndCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: DateTime.now(),
    );

    await widget.state.addShift(shift);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Shift assigned to ${_selectedEmployee!.firstName} on ${AppUtils.formatDate(_selectedDate)}',
          ),
          backgroundColor: AppTheme.accent,
        ),
      );
      setState(() {
        _selectedEmployee = null;
        _selectedShiftType = 'Morning';
        _notesCtrl.clear();
        _showPreview = false;
        _isSaving = false;
        _updateDefaultTimes();
      });
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isDark;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
