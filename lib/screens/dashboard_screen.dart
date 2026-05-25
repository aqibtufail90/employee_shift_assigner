import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shiftsync/service/app_state.dart';
import 'package:shiftsync/utils/app_theme.dart';

import '../utils/app_utils.dart';
import '../widgets/common_widgets.dart';

/// Responsive breakpoints
class _BP {
  static const double sm = 480;
  static const double md = 768;
  static const double lg = 1024;
}

class DashboardScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onAddShift;
  final VoidCallback onViewGrid;

  const DashboardScreen({
    super.key,
    required this.state,
    required this.onAddShift,
    required this.onViewGrid,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;
    final today = DateTime.now();
    final todayShifts = state.todayShifts;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= _BP.md;

    // Responsive horizontal padding
    final hPad = width >= _BP.lg
        ? width * 0.1
        : width >= _BP.md
            ? 32.0
            : 20.0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, isDark, state, width),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildGreeting(context, isDark, today, width),
                const SizedBox(height: 24),
                _buildStatsRow(context, state, width),
                const SizedBox(height: 24),
                if (isWide)
                  // Wide: chart + today side by side
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          flex: 3,
                          child:
                              _buildWeeklyChart(context, isDark, state, width)),
                      const SizedBox(width: 20),
                      Expanded(
                          flex: 2,
                          child: _buildTodaySection(
                              context, isDark, todayShifts, state, width)),
                    ],
                  )
                else ...[
                  _buildWeeklyChart(context, isDark, state, width),
                  const SizedBox(height: 24),
                  _buildTodaySection(
                      context, isDark, todayShifts, state, width),
                ],
                const SizedBox(height: 24),
                _buildQuickActions(context, width),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(
      BuildContext context, bool isDark, AppState state, double width) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      snap: true,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.schedule_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ShiftSync',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: width < _BP.sm ? 16 : 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
              ),
              Text(
                state.businessName,
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: isDark ? AppTheme.darkSubtext : AppTheme.lightSubtext,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            state.isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            color: isDark ? AppTheme.darkSubtext : AppTheme.lightSubtext,
          ),
          onPressed: state.toggleDarkMode,
        ),
      ],
    );
  }

  Widget _buildGreeting(
      BuildContext context, bool isDark, DateTime today, double width) {
    final hour = today.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final emoji = hour < 12
        ? '☀️'
        : hour < 17
            ? '🌤️'
            : '🌙';

    final isSmall = width < _BP.sm;

    return Container(
      padding: EdgeInsets.all(isSmall ? 16 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting $emoji',
                  style: GoogleFonts.dmSans(
                    color: Colors.white70,
                    fontSize: isSmall ? 12 : 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, MMMM d').format(today),
                  style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: isSmall ? 18 : 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _greetingChip(
                      '${widget.state.todayShiftCount} shifts today',
                      Icons.today_rounded,
                    ),
                    _greetingChip(
                      '${widget.state.totalActiveEmployees} staff',
                      Icons.group_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _greetingChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, AppState state, double width) {
    // On wide screens, show all 4 cards in a single row
    final isWide = width >= _BP.md;

    final cards = [
      StatCard(
        label: 'Active Staff',
        value: '${state.totalActiveEmployees}',
        icon: Icons.people_rounded,
        color: AppTheme.primary,
      ),
      StatCard(
        label: "Today's Shifts",
        value: '${state.todayShiftCount}',
        icon: Icons.today_rounded,
        color: AppTheme.accent,
      ),
      StatCard(
        label: 'This Week',
        value: '${state.weekShiftCount}',
        icon: Icons.date_range_rounded,
        color: AppTheme.accentAmber,
      ),
      StatCard(
        label: 'Week',
        value: AppUtils.formatWeekRange(state.selectedWeekStart),
        icon: Icons.calendar_view_week_rounded,
        color: AppTheme.accentWarm,
        subtitle: AppUtils.isCurrentWeek(state.selectedWeekStart)
            ? 'Current week'
            : 'Selected week',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Overview'),
        const SizedBox(height: 12),
        if (isWide)
          Row(
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: cards[i]),
              ]
            ],
          )
        else ...[
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 12),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: 12),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildWeeklyChart(
      BuildContext context, bool isDark, AppState state, double width) {
    final counts = state.dailyCounts;
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxValue = counts.values.isEmpty
        ? 4.0
        : counts.values.reduce((a, b) => a > b ? a : b).toDouble() + 1;
    final double maxY = maxValue.clamp(4.0, double.infinity).toDouble();

    // Taller chart on wide screens
    final chartHeight = width >= _BP.lg ? 220.0 : 180.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Weekly Shifts',
          actionLabel: 'Grid View →',
          onAction: widget.onViewGrid,
        ),
        const SizedBox(height: 12),
        Container(
          height: chartHeight,
          padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              barTouchData: BarTouchData(enabled: true),
              titlesData: FlTitlesData(
                show: true,
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: 1,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : AppTheme.lightSubtext,
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= days.length)
                        return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          days[idx],
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : AppTheme.lightSubtext,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 1,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(days.length, (i) {
                final count = (counts[days[i]] ?? 0).toDouble();
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: count,
                      gradient: const LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [AppTheme.primary, AppTheme.primaryLight],
                      ),
                      width: width >= _BP.lg ? 28 : 22,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(6)),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxY,
                        color: (isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder)
                            .withOpacity(0.3),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildTodaySection(BuildContext context, bool isDark, List shifts,
      AppState state, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Today's Duty",
          actionLabel: shifts.isNotEmpty ? 'See all →' : null,
          onAction: widget.onViewGrid,
        ),
        const SizedBox(height: 12),
        if (shifts.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.check_circle_outline_rounded,
                      color: AppTheme.accent, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('All clear!',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 14)),
                      Text(
                        'No shifts scheduled for today.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ...shifts.take(3).map((shift) {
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
            );
          }),
      ],
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildQuickActions(BuildContext context, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Quick Actions'),
        const SizedBox(height: 12),
        // On very wide screens, constrain width of action buttons
        ConstrainedBox(
          constraints:
              BoxConstraints(maxWidth: width >= _BP.lg ? 480 : double.infinity),
          child: Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.add_circle_rounded,
                  label: 'Add Shift',
                  color: AppTheme.primary,
                  onTap: widget.onAddShift,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.grid_view_rounded,
                  label: 'Week Grid',
                  color: AppTheme.accent,
                  onTap: widget.onViewGrid,
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
