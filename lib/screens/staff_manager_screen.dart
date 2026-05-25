import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shiftsync/model/employee.dart';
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

class StaffManagerScreen extends StatefulWidget {
  final AppState state;

  const StaffManagerScreen({super.key, required this.state});

  @override
  State<StaffManagerScreen> createState() => _StaffManagerScreenState();
}

class _StaffManagerScreenState extends State<StaffManagerScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= _BP.md;
    final employees = widget.state.employees
        .where((e) =>
            _searchQuery.isEmpty ||
            e.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            e.role.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Directory'),
        actions: [
          TextButton.icon(
            onPressed: () => _showAddEmployeeSheet(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text('Add',
                style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
            style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              _buildSearchBar(context, isDark),
              _buildRoleChips(context, isDark, employees),
              Expanded(
                child: employees.isEmpty
                    ? EmptyState(
                        icon: Icons.people_outline_rounded,
                        title: _searchQuery.isNotEmpty
                            ? 'No results found'
                            : 'No staff yet',
                        subtitle: _searchQuery.isNotEmpty
                            ? 'Try a different name or role'
                            : 'Add your first team member to get started',
                        actionLabel:
                            _searchQuery.isEmpty ? 'Add Employee' : null,
                        onAction: () => _showAddEmployeeSheet(context),
                      )
                    : isWide
                        ? _buildWideGrid(context, isDark, employees)
                        : _buildNarrowList(context, isDark, employees),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        style: GoogleFonts.dmSans(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search by name or role…',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _searchQuery = ''),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildRoleChips(
      BuildContext context, bool isDark, List<Employee> employees) {
    final roles = <String>{};
    for (final e in widget.state.employees) {
      roles.add(e.role);
    }

    if (roles.isEmpty) return const SizedBox(height: 12);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _RoleChip(
            label: 'All (${widget.state.employees.length})',
            isSelected: _searchQuery.isEmpty || !roles.contains(_searchQuery),
            onTap: () => setState(() => _searchQuery = ''),
          ),
          ...roles.map((r) => _RoleChip(
                label:
                    '$r (${widget.state.employees.where((e) => e.role == r).length})',
                isSelected: _searchQuery == r,
                onTap: () => setState(() => _searchQuery = r),
              )),
        ],
      ),
    );
  }

  /// Grid view for tablets/desktops
  Widget _buildWideGrid(
      BuildContext context, bool isDark, List<Employee> employees) {
    final width = MediaQuery.of(context).size.width;
    // 3 columns on lg+, 2 columns on md
    final crossAxisCount = width >= _BP.lg ? 3 : 2;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.4,
      ),
      itemCount: employees.length,
      itemBuilder: (_, i) => _EmployeeCard(
        employee: employees[i],
        isDark: isDark,
        shiftCount: widget.state.getShiftsForEmployee(employees[i].id).length,
        onEdit: () => _showAddEmployeeSheet(context, employees[i]),
        onDelete: () => _confirmDelete(context, employees[i]),
      ),
    );
  }

  Widget _buildNarrowList(
      BuildContext context, bool isDark, List<Employee> employees) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: employees.length,
      itemBuilder: (_, i) => _EmployeeCard(
        employee: employees[i],
        isDark: isDark,
        shiftCount: widget.state.getShiftsForEmployee(employees[i].id).length,
        onEdit: () => _showAddEmployeeSheet(context, employees[i]),
        onDelete: () => _confirmDelete(context, employees[i]),
      ),
    );
  }

  void _showAddEmployeeSheet(BuildContext context, [Employee? employee]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEmployeeSheet(
        state: widget.state,
        existing: employee,
      ),
    ).then((_) => setState(() {}));
  }

  void _confirmDelete(BuildContext context, Employee emp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove ${emp.firstName}?'),
        content: Text(
          'This will hide ${emp.fullName} from your staff list. Their past shifts will still appear in history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await widget.state.deleteEmployee(emp.id);
              setState(() {});
            },
            child: Text('Remove', style: TextStyle(color: AppTheme.accentWarm)),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.darkBorder,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : null,
          ),
        ),
      ),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  final Employee employee;
  final bool isDark;
  final int shiftCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EmployeeCard({
    required this.employee,
    required this.isDark,
    required this.shiftCount,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Row(
        children: [
          EmployeeAvatar(
            initials: employee.initials,
            colorHex: employee.colorHex,
            radius: 24,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  employee.fullName,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _InfoChip(label: employee.role, icon: Icons.badge_rounded),
                    _InfoChip(
                        label: '$shiftCount shifts',
                        icon: Icons.schedule_rounded),
                  ],
                ),
                if (employee.phone != null && employee.phone!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.phone_rounded,
                        size: 12,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : AppTheme.lightSubtext,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          employee.phone!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert_rounded,
              color: isDark ? AppTheme.darkSubtext : AppTheme.lightSubtext,
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
            onSelected: (v) {
              if (v == 'edit') onEdit();
              if (v == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(
                value: 'delete',
                child: Text('Remove',
                    style: TextStyle(color: AppTheme.accentWarm)),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.05, end: 0);
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _InfoChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (isDark ? AppTheme.darkBorder : AppTheme.lightBorder)
            .withOpacity(0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppTheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.darkText : AppTheme.lightText,
            ),
          ),
        ],
      ),
    );
  }
}

// ──── ADD/EDIT EMPLOYEE BOTTOM SHEET ────
class _AddEmployeeSheet extends StatefulWidget {
  final AppState state;
  final Employee? existing;

  const _AddEmployeeSheet({required this.state, this.existing});

  @override
  State<_AddEmployeeSheet> createState() => _AddEmployeeSheetState();
}

class _AddEmployeeSheetState extends State<_AddEmployeeSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _roleCtrl;
  late TextEditingController _phoneCtrl;
  late String _selectedColorHex;
  bool _isSaving = false;

  static const List<String> _commonRoles = [
    'Cashier',
    'Manager',
    'Supervisor',
    'Team Lead',
    'Associate',
    'Barista',
    'Chef',
    'Waiter',
    'Driver',
    'Security',
    'Cleaner',
    'Receptionist',
  ];

  @override
  void initState() {
    super.initState();
    final emp = widget.existing;
    _firstNameCtrl = TextEditingController(text: emp?.firstName ?? '');
    _lastNameCtrl = TextEditingController(text: emp?.lastName ?? '');
    _roleCtrl = TextEditingController(text: emp?.role ?? '');
    _phoneCtrl = TextEditingController(text: emp?.phone ?? '');
    _selectedColorHex = emp?.colorHex ?? AppTheme.avatarColors[0];
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _roleCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = widget.existing != null;
    final width = MediaQuery.of(context).size.width;
    // On wide screens, show sheet as a centered dialog-like panel
    final isWide = width >= _BP.md;

    Widget sheet = Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        isWide ? 32 : 20,
        16,
        isWide ? 32 : 20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isEditing ? 'Edit Employee' : 'New Employee',
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration:
                        const InputDecoration(labelText: 'First Name *'),
                    validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lastNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Last Name'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // On wide screens, role + phone side by side
            if (isWide)
              Row(
                children: [
                  Expanded(child: _buildRoleField(isDark)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildPhoneField()),
                ],
              )
            else ...[
              _buildRoleField(isDark),
              const SizedBox(height: 12),
              _buildPhoneField(),
            ],
            const SizedBox(height: 16),
            Text('Avatar Color', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppTheme.avatarColors.map((hex) {
                final color = AppUtils.hexToColor(hex);
                final isSelected = _selectedColorHex == hex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColorHex = hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? color : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration:
                            BoxDecoration(color: color, shape: BoxShape.circle),
                        child: isSelected
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 14)
                            : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(isEditing ? 'Update Employee' : 'Add Employee'),
              ),
            ),
          ],
        ),
      ),
    );

    // On wide screens, constrain the sheet width
    if (isWide) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: sheet,
        ),
      );
    }
    return sheet;
  }

  Widget _buildRoleField(bool isDark) => TextFormField(
        controller: _roleCtrl,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Role / Position *',
          suffixIcon: PopupMenuButton<String>(
            icon: const Icon(Icons.arrow_drop_down_rounded),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
            onSelected: (v) => setState(() => _roleCtrl.text = v),
            itemBuilder: (_) => _commonRoles
                .map((r) => PopupMenuItem(value: r, child: Text(r)))
                .toList(),
          ),
        ),
        validator: (v) => v!.trim().isEmpty ? 'Required' : null,
      );

  Widget _buildPhoneField() => TextFormField(
        controller: _phoneCtrl,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          labelText: 'Phone (optional)',
          prefixIcon: Icon(Icons.phone_rounded, size: 18),
        ),
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    if (widget.existing != null) {
      widget.existing!.firstName = _firstNameCtrl.text.trim();
      widget.existing!.lastName = _lastNameCtrl.text.trim();
      widget.existing!.role = _roleCtrl.text.trim();
      widget.existing!.phone =
          _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim();
      widget.existing!.colorHex = _selectedColorHex;
      await widget.state.updateEmployee(widget.existing!);
    } else {
      final emp = Employee(
        id: const Uuid().v4(),
        firstName: _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        role: _roleCtrl.text.trim(),
        colorHex: _selectedColorHex,
        createdAt: DateTime.now(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      );
      await widget.state.addEmployee(emp);
    }

    if (mounted) Navigator.pop(context);
  }
}
