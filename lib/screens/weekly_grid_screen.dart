import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shiftsync/model/shift.dart';
import 'package:shiftsync/service/app_state.dart';
import 'package:shiftsync/utils/app_theme.dart';

import '../utils/app_utils.dart';
import '../widgets/common_widgets.dart';

class _BP {
  static const double sm = 480;
  static const double md = 768;
  static const double lg = 1024;
}

class WeeklyGridScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onAddShift;

  const WeeklyGridScreen({
    super.key,
    required this.state,
    required this.onAddShift,
  });

  @override
  State<WeeklyGridScreen> createState() => _WeeklyGridScreenState();
}

class _WeeklyGridScreenState extends State<WeeklyGridScreen> {
  int? _selectedDayIndex;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;
    final weekDays = AppUtils.getWeekDays(state.selectedWeekStart);
    final isCurrentWeek = AppUtils.isCurrentWeek(state.selectedWeekStart);
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= _BP.md;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Grid'),
        actions: [
          if (!isCurrentWeek)
            TextButton(
              onPressed: state.goToCurrentWeek,
              child: Text(
                'Today',
                style: GoogleFonts.dmSans(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildWeekNav(context, isDark, state),
          // On wide screens, replace horizontal day scroll with
          // a fixed-width row of day pills
          isWide
              ? _buildWideDaySelector(context, isDark, weekDays, state)
              : _buildDaySelector(context, isDark, weekDays, state),
          Expanded(
            child: _selectedDayIndex == null
                ? (isWide
                    ? _buildWideGrid(context, isDark, weekDays, state)
                    : _buildFullGrid(context, isDark, weekDays, state))
                : _buildDayDetail(
                    context, isDark, weekDays[_selectedDayIndex!], state),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddShift,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Add Shift',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildWeekNav(BuildContext context, bool isDark, AppState state) {
    final width = MediaQuery.of(context).size.width;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: width >= _BP.lg ? 32 : 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              state.goToPreviousWeek();
              setState(() => _selectedDayIndex = null);
            },
            icon: const Icon(Icons.chevron_left_rounded),
            style: IconButton.styleFrom(
              backgroundColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Column(
            children: [
              Text(
                AppUtils.formatWeekRange(state.selectedWeekStart),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 15),
              ),
              if (AppUtils.isCurrentWeek(state.selectedWeekStart))
                Text(
                  'Current Week',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          IconButton(
            onPressed: () {
              state.goToNextWeek();
              setState(() => _selectedDayIndex = null);
            },
            icon: const Icon(Icons.chevron_right_rounded),
            style: IconButton.styleFrom(
              backgroundColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  /// Scrollable horizontal day selector (mobile)
  Widget _buildDaySelector(
      BuildContext context, bool isDark, List<DateTime> days, AppState state) {
    return Container(
      height: 76,
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: 7,
        itemBuilder: (_, i) => _dayPill(context, isDark, days[i], i, state),
      ),
    );
  }

  /// Non-scrolling, evenly spaced day selector (tablet/desktop)
  Widget _buildWideDaySelector(
      BuildContext context, bool isDark, List<DateTime> days, AppState state) {
    final width = MediaQuery.of(context).size.width;
    final hPad = width >= _BP.lg ? 32.0 : 16.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 10),
      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
      child: Row(
        children: List.generate(7, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < 6 ? 8 : 0),
              child: _dayPill(context, isDark, days[i], i, state),
            ),
          );
        }),
      ),
    );
  }

  Widget _dayPill(BuildContext context, bool isDark, DateTime day, int index,
      AppState state) {
    final isToday = AppUtils.isToday(day);
    final isSelected = _selectedDayIndex == index;
    final shiftCount = state.getShiftsForDay(day).length;

    return GestureDetector(
      onTap: () => setState(() {
        _selectedDayIndex = isSelected ? null : index;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary
              : isToday
                  ? AppTheme.primary.withOpacity(0.12)
                  : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppTheme.primary
                : isToday
                    ? AppTheme.primary.withOpacity(0.4)
                    : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppUtils.formatDay(day),
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : isToday
                        ? AppTheme.primary
                        : (isDark
                            ? AppTheme.darkSubtext
                            : AppTheme.lightSubtext),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppUtils.formatDayNum(day),
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? Colors.white
                        : isToday
                            ? AppTheme.primary
                            : (isDark ? AppTheme.darkText : AppTheme.lightText),
                  ),
                ),
                if (shiftCount > 0) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.3)
                          : AppTheme.accent.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$shiftCount',
                      style: GoogleFonts.dmSans(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Narrow: vertical list of day rows
  Widget _buildFullGrid(
      BuildContext context, bool isDark, List<DateTime> days, AppState state) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 7,
      itemBuilder: (_, i) {
        final day = days[i];
        final dayShifts = state.getShiftsForDay(day);
        final isToday = AppUtils.isToday(day);

        return _DayRow(
          day: day,
          shifts: dayShifts,
          isToday: isToday,
          isDark: isDark,
          state: state,
          onTap: () => setState(() => _selectedDayIndex = i),
          onDeleteShift: (id) async {
            await state.deleteShift(id);
            setState(() {});
          },
        );
      },
    );
  }

  /// Wide: 7-column horizontal grid (one column per day)
  Widget _buildWideGrid(
      BuildContext context, bool isDark, List<DateTime> days, AppState state) {
    final width = MediaQuery.of(context).size.width;
    final hPad = width >= _BP.lg ? 24.0 : 16.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(7, (i) {
          final day = days[i];
          final dayShifts = state.getShiftsForDay(day);
          final isToday = AppUtils.isToday(day);
          final isSelected = _selectedDayIndex == i;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _selectedDayIndex = isSelected ? null : i;
              }),
              child: Container(
                margin: EdgeInsets.only(right: i < 6 ? 8 : 0),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primary.withOpacity(0.06)
                      : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isToday
                        ? AppTheme.primary.withOpacity(0.4)
                        : isSelected
                            ? AppTheme.primary.withOpacity(0.3)
                            : (isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder),
                    width: isToday ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Day header
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isToday
                            ? AppTheme.primary.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppUtils.formatDay(day).substring(0, 3),
                                  style: GoogleFonts.dmSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isToday
                                        ? AppTheme.primary
                                        : (isDark
                                            ? AppTheme.darkSubtext
                                            : AppTheme.lightSubtext),
                                  ),
                                ),
                                Text(
                                  AppUtils.formatDayNum(day),
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: isToday
                                        ? AppTheme.primary
                                        : (isDark
                                            ? AppTheme.darkText
                                            : AppTheme.lightText),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (dayShifts.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppTheme.accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${dayShifts.length}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.accent,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    // Shift chips
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: dayShifts.isEmpty
                            ? [
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    'No shifts',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      color: isDark
                                          ? AppTheme.darkSubtext
                                          : AppTheme.lightSubtext,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ]
                            : dayShifts.map((s) {
                                final emp = state.getEmployeeById(s.employeeId);
                                final color =
                                    AppUtils.shiftTypeColor(s.shiftType);
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 5),
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: color.withOpacity(0.25)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          if (emp != null)
                                            EmployeeAvatar(
                                              initials: emp.initials,
                                              colorHex: emp.colorHex,
                                              radius: 8,
                                            ),
                                          if (emp != null)
                                            const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              emp?.firstName ?? '?',
                                              style: GoogleFonts.dmSans(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: isDark
                                                    ? AppTheme.darkText
                                                    : AppTheme.lightText,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${s.startTime}–${s.endTime}',
                                        style: GoogleFonts.dmSans(
                                          fontSize: 9,
                                          color: color,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDayDetail(
      BuildContext context, bool isDark, DateTime day, AppState state) {
    final dayShifts = state.getShiftsForDay(day);
    final width = MediaQuery.of(context).size.width;
    final hPad = width >= _BP.lg ? 32.0 : 16.0;

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 10),
          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          child: Row(
            children: [
              Text(
                AppUtils.formatDate(day),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              if (AppUtils.isToday(day))
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Today',
                    style: GoogleFonts.dmSans(
                      color: AppTheme.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const Spacer(),
              Text(
                '${dayShifts.length} shift${dayShifts.length != 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        Expanded(
          child: dayShifts.isEmpty
              ? EmptyState(
                  icon: Icons.event_available_rounded,
                  title: 'No shifts this day',
                  subtitle: 'Add a shift to get started',
                  actionLabel: 'Add Shift',
                  onAction: widget.onAddShift,
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: ListView.builder(
                      padding:
                          EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
                      itemCount: dayShifts.length,
                      itemBuilder: (_, i) {
                        final shift = dayShifts[i];
                        final emp = state.getEmployeeById(shift.employeeId);
                        if (emp == null) return const SizedBox();
                        return ShiftCard(
                          employeeName: emp.fullName,
                          role: emp.role,
                          colorHex: emp.colorHex,
                          initials: emp.initials,
                          shiftType: shift.shiftType,
                          timeRange: shift.timeRange,
                          notes: shift.notes,
                          onDelete: () async {
                            final confirmed = await _confirmDelete(context);
                            if (confirmed) await state.deleteShift(shift.id);
                          },
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Delete Shift'),
            content: const Text('Are you sure you want to delete this shift?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Delete',
                    style: TextStyle(color: AppTheme.accentWarm)),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _DayRow extends StatelessWidget {
  final DateTime day;
  final List<Shift> shifts;
  final bool isToday;
  final bool isDark;
  final AppState state;
  final VoidCallback onTap;
  final Function(String) onDeleteShift;

  const _DayRow({
    required this.day,
    required this.shifts,
    required this.isToday,
    required this.isDark,
    required this.state,
    required this.onTap,
    required this.onDeleteShift,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isToday
                ? AppTheme.primary.withOpacity(0.4)
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            width: isToday ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isToday
                    ? AppTheme.primary.withOpacity(0.08)
                    : Colors.transparent,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(
                children: [
                  Text(
                    AppUtils.formatDay(day),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isToday
                          ? AppTheme.primary
                          : (isDark
                              ? AppTheme.darkSubtext
                              : AppTheme.lightSubtext),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppUtils.formatDayNum(day),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isToday
                          ? AppTheme.primary
                          : (isDark ? AppTheme.darkText : AppTheme.lightText),
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Today',
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    '${shifts.length} shift${shifts.length != 1 ? 's' : ''}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color:
                        isDark ? AppTheme.darkSubtext : AppTheme.lightSubtext,
                  ),
                ],
              ),
            ),
            if (shifts.isNotEmpty) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: shifts.map((s) {
                    final emp = state.getEmployeeById(s.employeeId);
                    final color = AppUtils.shiftTypeColor(s.shiftType);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (emp != null)
                            EmployeeAvatar(
                              initials: emp.initials,
                              colorHex: emp.colorHex,
                              radius: 10,
                            ),
                          if (emp != null) const SizedBox(width: 6),
                          Text(
                            emp?.firstName ?? 'Unknown',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppTheme.darkText
                                  : AppTheme.lightText,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '· ${s.startTime}',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              color: color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'No shifts',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
              ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0),
    );
  }
}
