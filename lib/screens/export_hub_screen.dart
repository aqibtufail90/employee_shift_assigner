import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shiftsync/service/app_state.dart';
import 'package:shiftsync/utils/app_theme.dart';

import '../utils/app_utils.dart';
import '../widgets/common_widgets.dart';

class _BP {
  static const double sm = 480;
  static const double md = 768;
  static const double lg = 1024;
}

class ExportHubScreen extends StatefulWidget {
  final AppState state;

  const ExportHubScreen({super.key, required this.state});

  @override
  State<ExportHubScreen> createState() => _ExportHubScreenState();
}

class _ExportHubScreenState extends State<ExportHubScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isExporting = false;
  String _exportStatus = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;
    final weekShifts = state.weekShifts;
    final width = MediaQuery.of(context).size.width;

    // Center content on very wide screens
    final hPad = width >= _BP.lg
        ? width * 0.1
        : width >= _BP.md
            ? 32.0
            : 20.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Export & Share')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
            children: [
              _buildWeekSummary(
                  context, isDark, weekShifts.length, state, width),
              const SizedBox(height: 20),
              _buildExportOptions(context, isDark, width),
              const SizedBox(height: 20),
              _buildSchedulePreview(context, isDark, state, width),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekSummary(BuildContext context, bool isDark, int shiftCount,
      AppState state, double width) {
    return Container(
      padding: EdgeInsets.all(width < _BP.sm ? 16 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.ios_share_rounded,
                  color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Text(
                'Export Hub',
                style: GoogleFonts.dmSans(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppUtils.formatWeekRange(state.selectedWeekStart),
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white,
              fontSize: width < _BP.sm ? 15 : 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _summaryPill('$shiftCount shifts', Icons.schedule_rounded),
              _summaryPill(
                  '${state.totalActiveEmployees} staff', Icons.people_rounded),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _summaryPill(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.dmSans(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOptions(BuildContext context, bool isDark, double width) {
    final isWide = width >= _BP.md;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Export Options'),
        const SizedBox(height: 12),
        if (isWide)
          // On wide screens: all three cards in one row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ExportOptionCard(
                  icon: Icons.text_snippet_rounded,
                  title: 'Text Summary',
                  subtitle: 'Share via WhatsApp, SMS, or any chat',
                  color: AppTheme.accent,
                  isDark: isDark,
                  onTap: _exportAsText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ExportOptionCard(
                  icon: Icons.image_rounded,
                  title: 'PNG Image',
                  subtitle: 'Beautiful formatted schedule image',
                  color: AppTheme.accentAmber,
                  isDark: isDark,
                  onTap: _exportAsImage,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ExportOptionCard(
                  icon: Icons.copy_rounded,
                  title: 'Copy to Clipboard',
                  subtitle: 'Paste anywhere instantly',
                  color: AppTheme.primaryLight,
                  isDark: isDark,
                  onTap: _copyToClipboard,
                ),
              ),
            ],
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: _ExportOptionCard(
                  icon: Icons.text_snippet_rounded,
                  title: 'Text Summary',
                  subtitle: 'Share via WhatsApp, SMS, or any chat',
                  color: AppTheme.accent,
                  isDark: isDark,
                  onTap: _exportAsText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ExportOptionCard(
                  icon: Icons.image_rounded,
                  title: 'PNG Image',
                  subtitle: 'Beautiful formatted schedule image',
                  color: AppTheme.accentAmber,
                  isDark: isDark,
                  onTap: _exportAsImage,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ExportOptionCard(
            icon: Icons.copy_rounded,
            title: 'Copy to Clipboard',
            subtitle: 'Paste anywhere instantly',
            color: AppTheme.primaryLight,
            isDark: isDark,
            onTap: _copyToClipboard,
            fullWidth: true,
          ),
        ],
        if (_exportStatus.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppTheme.accent, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _exportStatus,
                    style: GoogleFonts.dmSans(
                        color: AppTheme.accent, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _buildSchedulePreview(
      BuildContext context, bool isDark, AppState state, double width) {
    final weekDays = AppUtils.getWeekDays(state.selectedWeekStart);
    final empMap = {for (final e in state.employees) e.id: e};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Schedule Preview'),
        const SizedBox(height: 12),
        // On wide screens, constrain the preview width to look like a document
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width >= _BP.md ? 680 : double.infinity,
            ),
            child: Screenshot(
              controller: _screenshotController,
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color:
                          isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Container(
                      padding: EdgeInsets.all(width < _BP.sm ? 12 : 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryDark],
                        ),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.schedule_rounded,
                                color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.businessName,
                                  style: GoogleFonts.spaceGrotesk(
                                    color: Colors.white,
                                    fontSize: width < _BP.sm ? 14 : 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Weekly Schedule · ${AppUtils.formatWeekRange(state.selectedWeekStart)}',
                                  style: GoogleFonts.dmSans(
                                      color: Colors.white70, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'ShiftSync',
                            style: GoogleFonts.spaceGrotesk(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: weekDays.map((day) {
                          final dayShifts = state.getShiftsForDay(day);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: AppUtils.isToday(day)
                                  ? AppTheme.primary.withOpacity(0.06)
                                  : (isDark
                                      ? AppTheme.darkBg
                                      : AppTheme.lightBg),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppUtils.isToday(day)
                                    ? AppTheme.primary.withOpacity(0.2)
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: width < _BP.sm ? 44 : 52,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      children: [
                                        Text(
                                          AppUtils.formatDay(day)
                                              .substring(0, 3),
                                          style: GoogleFonts.dmSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: AppUtils.isToday(day)
                                                ? AppTheme.primary
                                                : (isDark
                                                    ? AppTheme.darkSubtext
                                                    : AppTheme.lightSubtext),
                                          ),
                                        ),
                                        Text(
                                          AppUtils.formatDayNum(day),
                                          style: GoogleFonts.spaceGrotesk(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppUtils.isToday(day)
                                                ? AppTheme.primary
                                                : (isDark
                                                    ? AppTheme.darkText
                                                    : AppTheme.lightText),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: dayShifts.isEmpty ? 46 : null,
                                  color: isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder,
                                ),
                                Expanded(
                                  child: dayShifts.isEmpty
                                      ? Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Text(
                                            'No shifts',
                                            style: GoogleFonts.dmSans(
                                              fontSize: 12,
                                              color: isDark
                                                  ? AppTheme.darkSubtext
                                                  : AppTheme.lightSubtext,
                                            ),
                                          ),
                                        )
                                      : Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Wrap(
                                            spacing: 5,
                                            runSpacing: 5,
                                            children: dayShifts.map((s) {
                                              final emp = empMap[s.employeeId];
                                              final color =
                                                  AppUtils.shiftTypeColor(
                                                      s.shiftType);
                                              return Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: color.withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  border: Border.all(
                                                      color: color
                                                          .withOpacity(0.3)),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      emp?.firstName ?? '?',
                                                      style: GoogleFonts.dmSans(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: isDark
                                                            ? AppTheme.darkText
                                                            : AppTheme
                                                                .lightText,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${s.shiftType} ${s.startTime}–${s.endTime}',
                                                      style: GoogleFonts.dmSans(
                                                        fontSize: 9,
                                                        color: color,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_rounded,
                              size: 12, color: AppTheme.accent),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Generated by ShiftSync · ${AppUtils.formatDate(DateTime.now())}',
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                color: isDark
                                    ? AppTheme.darkSubtext
                                    : AppTheme.lightSubtext,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Future<void> _exportAsText() async {
    setState(() => _isExporting = true);
    try {
      final state = widget.state;
      final empMap = {for (final e in state.employees) e.id: e};
      final text = AppUtils.generateScheduleText(
        businessName: state.businessName,
        weekStart: state.selectedWeekStart,
        shifts: state.weekShifts,
        employeeMap: empMap,
      );
      await Share.share(text,
          subject: '${state.businessName} – Weekly Schedule');
      setState(() => _exportStatus = 'Schedule shared successfully!');
    } catch (e) {
      setState(() => _exportStatus = 'Error: ${e.toString()}');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _exportAsImage() async {
    setState(() => _isExporting = true);
    try {
      final imageBytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (imageBytes == null) return;

      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/shiftsync_schedule_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: '${widget.state.businessName} – Weekly Schedule',
      );
      setState(() => _exportStatus = 'Image exported successfully!');
    } catch (e) {
      setState(() => _exportStatus = 'Error: ${e.toString()}');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _copyToClipboard() async {
    final state = widget.state;
    final empMap = {for (final e in state.employees) e.id: e};
    final text = AppUtils.generateScheduleText(
      businessName: state.businessName,
      weekStart: state.selectedWeekStart,
      shifts: state.weekShifts,
      employeeMap: empMap,
    );
    await Clipboard.setData(ClipboardData(text: text));
    setState(() => _exportStatus = 'Copied to clipboard!');
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _exportStatus = '');
    });
  }
}

class _ExportOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;
  final bool fullWidth;

  const _ExportOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isDark,
    required this.onTap,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: fullWidth
            ? Row(
                children: [
                  _icon(color),
                  const SizedBox(width: 14),
                  Expanded(child: _text(context)),
                  Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _icon(color),
                  const SizedBox(height: 10),
                  _text(context),
                ],
              ),
      ),
    );
  }

  Widget _icon(Color color) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      );

  Widget _text(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontSize: 14)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontSize: 11)),
        ],
      );
}
