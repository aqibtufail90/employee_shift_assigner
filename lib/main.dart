import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shiftsync/service/app_state.dart';
import 'package:shiftsync/service/hive_service.dart';
import 'package:shiftsync/utils/app_theme.dart';

import 'screens/dashboard_screen.dart';
import 'screens/weekly_grid_screen.dart';
import 'screens/staff_manager_screen.dart';
import 'screens/shift_allocator_screen.dart';
import 'screens/export_hub_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await HiveService.init();

  runApp(const ShiftSyncApp());
}

class ShiftSyncApp extends StatefulWidget {
  const ShiftSyncApp({super.key});

  @override
  State<ShiftSyncApp> createState() => _ShiftSyncAppState();
}

class _ShiftSyncAppState extends State<ShiftSyncApp> {
  late AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState();
    _appState.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShiftSync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainNavigation(state: _appState),
    );
  }
}

class MainNavigation extends StatefulWidget {
  final AppState state;

  const MainNavigation({super.key, required this.state});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;

    final screens = [
      DashboardScreen(
        state: state,
        onAddShift: () => _goToTab(3),
        onViewGrid: () => _goToTab(1),
      ),
      WeeklyGridScreen(
        state: state,
        onAddShift: () => _goToTab(3),
      ),
      StaffManagerScreen(state: state),
      ShiftAllocatorScreen(state: state),
      ExportHubScreen(state: state),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: _buildBottomNav(context, isDark),
    );
  }

  Widget _buildBottomNav(BuildContext context, bool isDark) {
    final items = [
      _NavItem(icon: Icons.dashboard_rounded, label: 'Home'),
      _NavItem(icon: Icons.grid_view_rounded, label: 'Grid'),
      _NavItem(icon: Icons.people_rounded, label: 'Staff'),
      _NavItem(icon: Icons.add_circle_rounded, label: 'Assign', isAction: true),
      _NavItem(icon: Icons.ios_share_rounded, label: 'Export'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final item = items[i];
              final isSelected = _currentIndex == i;

              if (item.isAction) {
                return GestureDetector(
                  onTap: () => _goToTab(i),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryLight],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(item.icon, color: Colors.white, size: 24),
                  ),
                );
              }

              return GestureDetector(
                onTap: () => _goToTab(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primary.withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 22,
                        color: isSelected
                            ? AppTheme.primary
                            : (isDark
                                ? AppTheme.darkSubtext
                                : AppTheme.lightSubtext),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected
                              ? AppTheme.primary
                              : (isDark
                                  ? AppTheme.darkSubtext
                                  : AppTheme.lightSubtext),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final bool isAction;

  const _NavItem(
      {required this.icon, required this.label, this.isAction = false});
}
