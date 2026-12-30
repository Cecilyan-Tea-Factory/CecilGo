import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_routes.dart';
import '../cecilgo_logo_mark_welcomescreen.dart';
import 'admin_notification_bell_button.dart';

enum _ManagementSegment { vehicle, user }

enum _VehicleFilterStatus {
  all('All'),
  active('Active'),
  inService('In Service'),
  idle('Idle');

  const _VehicleFilterStatus(this.label);
  final String label;
}

class _FuelLogEntry {
  const _FuelLogEntry({
    required this.litres,
    required this.ageLabel,
    required this.dateLabel,
    required this.isLatest,
  });

  final double litres;
  final String ageLabel;
  final String dateLabel;
  final bool isLatest;

  String get formattedLitres =>
      litres == litres.roundToDouble()
          ? litres.toStringAsFixed(1)
          : litres.toStringAsFixed(1);

  String get fillValue =>
      litres == litres.roundToDouble()
          ? litres.toInt().toString()
          : litres.toStringAsFixed(1);
}

class _ManagedVehicle {
  _ManagedVehicle({
    required this.plate,
    required this.typeLabel,
    required this.status,
    required this.driverName,
    required this.icon,
    required this.recentFuelEntries,
    this.gpsTrackerNo = '39756058LOU',
    this.mileage = '30',
    this.isFuelExpanded = false,
  });

  String plate;
  String typeLabel;
  _VehicleFilterStatus status;
  String driverName;
  IconData icon;
  String gpsTrackerNo;
  String mileage;
  final List<_FuelLogEntry> recentFuelEntries;
  bool isFuelExpanded;
}

enum _UserFilterStatus {
  all('All'),
  pending('Pending'),
  manager('Manager');

  const _UserFilterStatus(this.label);
  final String label;
}

enum _UserApprovalState { pending, verified, admin, rejected }

class _ManagedUser {
  _ManagedUser({
    required this.name,
    required this.userId,
    required this.roleLabel,
    required this.mobile,
    required this.email,
    required this.state,
    required this.avatarBg,
    this.showAuditLog = false,
  });

  final String name;
  final String userId;
  final String roleLabel;
  final String mobile;
  final String email;
  _UserApprovalState state;
  final Color avatarBg;
  final bool showAuditLog;
}

/// Admin Management Screen (Vehicle & User toggle, status filter pills,
/// expandable "Log Fuel Fill" card, user approval cards, and floating action button).
class AdminVehicleManagementView extends StatefulWidget {
  const AdminVehicleManagementView({
    super.key,
    this.initialUserTab = false,
  });

  final bool initialUserTab;

  @override
  State<AdminVehicleManagementView> createState() =>
      _AdminVehicleManagementViewState();
}

class _AdminVehicleManagementViewState
    extends State<AdminVehicleManagementView> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, TextEditingController> _fuelControllers = {};

  late _ManagementSegment _segment;
  _VehicleFilterStatus _selectedFilter = _VehicleFilterStatus.active;
  _UserFilterStatus _selectedUserFilter = _UserFilterStatus.all;
  String _searchQuery = '';

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  static const List<String> _monthAbbr = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDateFull(DateTime date) =>
      '${_monthAbbr[date.month - 1]} ${date.day}, ${date.year}';

  String _formatDateShort(DateTime date) =>
      '${_monthAbbr[date.month - 1]} ${date.day}';

  String _formatTime(TimeOfDay time) {
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  Future<void> _pickFuelDate() async {
    HapticFeedback.selectionClick();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0A4A25),
              onPrimary: Colors.white,
              surface: Color(0xFFEEF6F0),
              onSurface: Color(0xFF102418),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickFuelTime() async {
    HapticFeedback.selectionClick();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0A4A25),
              onPrimary: Colors.white,
              surface: Color(0xFFEEF6F0),
              onSurface: Color(0xFF102418),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  late final List<_ManagedVehicle> _vehicles;
  late final List<_ManagedUser> _users;

  static const List<String> _availableDrivers = [
    'Ruwan J.',
    'Nimal B.',
    'Saman K.',
    'Kasun P.',
    'Chamara D.',
  ];

  @override
  void initState() {
    super.initState();
    _segment = widget.initialUserTab
        ? _ManagementSegment.user
        : _ManagementSegment.vehicle;
    _users = [
      _ManagedUser(
        name: 'Saman Kumar',
        userId: 'MGR-42',
        roleLabel: 'Manager',
        mobile: '+94 77 123 8940',
        email: 'saman.k@cecilgo.lk',
        state: _UserApprovalState.pending,
        avatarBg: const Color(0xFF4F6B54),
      ),
      _ManagedUser(
        name: 'Ruwan Jayasinghe',
        userId: 'DRV-18',
        roleLabel: 'Driver',
        mobile: '+94 71 884 9201',
        email: '',
        state: _UserApprovalState.verified,
        avatarBg: const Color(0xFF285543),
      ),
      _ManagedUser(
        name: 'Dumindu Patabandi',
        userId: 'ADM-02',
        roleLabel: 'Admin',
        mobile: '+94 77 908 1122',
        email: 'duminda.r@cecilgo.lk',
        state: _UserApprovalState.admin,
        avatarBg: const Color(0xFF1E4432),
        showAuditLog: true,
      ),
    ];
    _vehicles = [
      _ManagedVehicle(
        plate: 'WP-2081',
        typeLabel: 'Cargo Truck',
        status: _VehicleFilterStatus.active,
        driverName: 'Ruwan J.',
        icon: Icons.local_shipping_outlined,
        isFuelExpanded: false,
        recentFuelEntries: [
          const _FuelLogEntry(
            litres: 42.0,
            ageLabel: '1d ago',
            dateLabel: 'Oct 23',
            isLatest: true,
          ),
          const _FuelLogEntry(
            litres: 38.5,
            ageLabel: '2d ago',
            dateLabel: 'Oct 22',
            isLatest: false,
          ),
        ],
      ),
      _ManagedVehicle(
        plate: 'EP-1210',
        typeLabel: 'Bulk Van',
        status: _VehicleFilterStatus.active,
        driverName: 'Nimal B.',
        icon: Icons.airport_shuttle_outlined,
        isFuelExpanded: false,
        recentFuelEntries: [
          const _FuelLogEntry(
            litres: 32.0,
            ageLabel: '1d ago',
            dateLabel: 'Oct 23',
            isLatest: true,
          ),
        ],
      ),
      _ManagedVehicle(
        plate: 'SG LF-6104',
        typeLabel: 'Leaf Lorry',
        status: _VehicleFilterStatus.inService,
        driverName: 'Unassigned',
        icon: Icons.build_outlined,
        recentFuelEntries: [],
      ),
      _ManagedVehicle(
        plate: 'WP NC-7715',
        typeLabel: 'Tea Carrier',
        status: _VehicleFilterStatus.idle,
        driverName: 'Saman K.',
        icon: Icons.local_shipping_outlined,
        recentFuelEntries: [],
      ),
    ];

    for (final v in _vehicles) {
      _fuelControllers[v.plate] = TextEditingController(
        text: v.plate == 'WP-2081' ? '45' : '30',
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    for (final c in _fuelControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  int _displayCountFor(_VehicleFilterStatus status) {
    // Shows realistic factory fleet counts aligned with the Management view.
    return switch (status) {
      _VehicleFilterStatus.all => 14,
      _VehicleFilterStatus.active => 9,
      _VehicleFilterStatus.inService => 3,
      _VehicleFilterStatus.idle => 2,
    };
  }

  List<_ManagedVehicle> get _filteredVehicles {
    return _vehicles.where((v) {
      if (_selectedFilter != _VehicleFilterStatus.all &&
          v.status != _selectedFilter) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        return v.plate.toLowerCase().contains(q) ||
            v.typeLabel.toLowerCase().contains(q) ||
            v.driverName.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  String _userDisplayCountFor(_UserFilterStatus status) {
    final pendingCount =
        _users.where((u) => u.state == _UserApprovalState.pending).length;
    return switch (status) {
      _UserFilterStatus.all => '43',
      _UserFilterStatus.pending => pendingCount.toString().padLeft(2, '0'),
      _UserFilterStatus.manager => '12',
    };
  }

  List<_ManagedUser> get _filteredUsers {
    return _users.where((u) {
      if (u.state == _UserApprovalState.rejected) return false;
      if (_selectedUserFilter == _UserFilterStatus.pending &&
          u.state != _UserApprovalState.pending) {
        return false;
      }
      if (_selectedUserFilter == _UserFilterStatus.manager &&
          u.roleLabel.toLowerCase() != 'manager') {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        return u.name.toLowerCase().contains(q) ||
            u.userId.toLowerCase().contains(q) ||
            u.roleLabel.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.mobile.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  void _approveUser(_ManagedUser user) {
    HapticFeedback.mediumImpact();
    setState(() => user.state = _UserApprovalState.verified);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Approved ${user.name} (${user.roleLabel}).',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _rejectUser(_ManagedUser user) {
    HapticFeedback.lightImpact();
    setState(() => user.state = _UserApprovalState.rejected);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Rejected approval request for ${user.name}.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFFB42318),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showAuditLogSheet(_ManagedUser user) {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'Audit Log',
      builder: (sheetContext) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCAD7CF),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Audit Log — ${user.name}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0E2919),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildAuditRow('Approved vehicle WP-2081 fuel log', 'Today, 08:40 AM'),
                  const SizedBox(height: 8),
                  _buildAuditRow('Updated driver shift for EP-1210', 'Yesterday, 04:15 PM'),
                  const SizedBox(height: 8),
                  _buildAuditRow('Signed in via Admin Console', 'Oct 23, 07:55 AM'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAuditRow(String action, String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F9F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0ECE4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 18, color: Color(0xFF0E4722)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF102418),
                  ),
                ),
                Text(
                  time,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B7B72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveFuelRecord(_ManagedVehicle vehicle) {
    HapticFeedback.mediumImpact();
    final controller = _fuelControllers[vehicle.plate];
    final raw = (controller?.text ?? '').trim();
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed <= 0) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Enter a valid fuel volume in litres.',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFFB42318),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    setState(() {
      final updated = vehicle.recentFuelEntries
          .map(
            (e) => _FuelLogEntry(
              litres: e.litres,
              ageLabel: e.ageLabel,
              dateLabel: e.dateLabel,
              isLatest: false,
            ),
          )
          .toList();
      vehicle.recentFuelEntries
        ..clear()
        ..add(
          _FuelLogEntry(
            litres: parsed,
            ageLabel: _formatTime(_selectedTime),
            dateLabel: _formatDateShort(_selectedDate),
            isLatest: true,
          ),
        )
        ..addAll(updated.take(2));
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Saved ${parsed.toStringAsFixed(1)} L fuel record for ${vehicle.plate}.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF074221),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showAssignDriverSheet(_ManagedVehicle vehicle) {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'Assign Driver',
      builder: (sheetContext) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCAD7CF),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Assign Driver — ${vehicle.plate}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0E2919),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final driver in _availableDrivers)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE7F5EC),
                        child: Text(
                          driver[0],
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F4C24),
                          ),
                        ),
                      ),
                      title: Text(
                        driver,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14211A),
                        ),
                      ),
                      trailing: vehicle.driverName == driver
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF146633),
                            )
                          : null,
                      onTap: () {
                        setState(() => vehicle.driverName = driver);
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                'Assigned $driver to ${vehicle.plate}.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: const Color(0xFF074221),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddVehicleDialog() {
    HapticFeedback.lightImpact();
    if (_segment != _ManagementSegment.vehicle) {
      _showAddUserDialog();
      return;
    }
    _showVehicleFormDialog();
  }

  void _showEditVehicleDialog(_ManagedVehicle vehicle) {
    HapticFeedback.selectionClick();
    _showVehicleFormDialog(existingVehicle: vehicle);
  }

  void _showVehicleFormDialog({_ManagedVehicle? existingVehicle}) {
    final isEditing = existingVehicle != null;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: isEditing ? 'Edit Vehicle' : 'Add Vehicle',
      barrierColor: const Color(0x6B07180E),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) {
        return _AddVehicleDialog(
          initialVehicle: existingVehicle,
          onCancel: () => Navigator.of(dialogContext).pop(),
          onSave: ({
            required String vehicleType,
            required String plate,
            required _VehicleFilterStatus status,
            required String gpsTrackerNo,
            required String driverName,
            required String mileage,
          }) {
            final icon = switch (vehicleType) {
              'Bulk Van' => Icons.airport_shuttle_outlined,
              'Leaf Lorry' => Icons.local_shipping_outlined,
              _ => Icons.local_shipping_outlined,
            };
            final normalizedDriver =
                driverName.isEmpty ? 'Unassigned' : driverName;

            setState(() {
              if (existingVehicle != null) {
                final oldPlate = existingVehicle.plate;
                existingVehicle
                  ..plate = plate
                  ..typeLabel = vehicleType
                  ..status = status
                  ..driverName = normalizedDriver
                  ..gpsTrackerNo = gpsTrackerNo
                  ..mileage = mileage
                  ..icon = icon;
                if (oldPlate != plate) {
                  final existingController = _fuelControllers.remove(oldPlate);
                  _fuelControllers[plate] =
                      existingController ?? TextEditingController(text: '30');
                }
              } else {
                _vehicles.insert(
                  0,
                  _ManagedVehicle(
                    plate: plate,
                    typeLabel: vehicleType,
                    status: status,
                    driverName: normalizedDriver,
                    gpsTrackerNo: gpsTrackerNo,
                    mileage: mileage,
                    icon: icon,
                    recentFuelEntries: [],
                  ),
                );
                _fuelControllers[plate] = TextEditingController(text: '30');
              }
              if (_selectedFilter != _VehicleFilterStatus.all) {
                _selectedFilter = status;
              }
            });
            Navigator.of(dialogContext).pop();
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    isEditing
                        ? 'Updated vehicle $plate ($vehicleType).'
                        : 'Added vehicle $plate ($vehicleType).',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: const Color(0xFF053B1D),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: curved,
                  builder: (_, _) {
                    final sigma = 5.0 * curved.value;
                    if (sigma < 0.08) return const SizedBox.expand();
                    return BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: curved,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddUserDialog() {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Add New User',
      barrierColor: const Color(0x6B07180E),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) {
        return _AddUserDialog(
          onCancel: () => Navigator.of(dialogContext).pop(),
          onSave: ({
            required _AddUserRoleOption role,
            required String uniqueUserId,
            required String fullName,
            required String mobile,
            required String email,
            required _AddUserStatusOption status,
          }) {
            final approvalState = switch (role) {
              _AddUserRoleOption.estateManager => _UserApprovalState.verified,
              _AddUserRoleOption.admin =>
                status == _AddUserStatusOption.pending
                    ? _UserApprovalState.pending
                    : _UserApprovalState.admin,
              _AddUserRoleOption.driver =>
                status == _AddUserStatusOption.pending
                    ? _UserApprovalState.pending
                    : _UserApprovalState.verified,
            };

            final roleBadgeLabel = switch (role) {
              _AddUserRoleOption.estateManager => 'Manager',
              _AddUserRoleOption.admin => 'Admin',
              _AddUserRoleOption.driver => 'Driver',
            };

            final avatarColor = switch (role) {
              _AddUserRoleOption.estateManager => const Color(0xFF4F6B54),
              _AddUserRoleOption.admin => const Color(0xFF1E4432),
              _AddUserRoleOption.driver => const Color(0xFF285543),
            };

            setState(() {
              _users.insert(
                0,
                _ManagedUser(
                  name: fullName,
                  userId: uniqueUserId.isEmpty
                      ? 'DRV-${(_users.length + 19).toString().padLeft(2, '0')}'
                      : uniqueUserId,
                  roleLabel: roleBadgeLabel,
                  mobile: mobile,
                  email: email,
                  state: approvalState,
                  avatarBg: avatarColor,
                  showAuditLog: role == _AddUserRoleOption.admin,
                ),
              );
              _selectedUserFilter = _UserFilterStatus.all;
            });

            Navigator.of(dialogContext).pop();
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    'Added ${role.label}: $fullName.',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: const Color(0xFF053B1D),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: curved,
                  builder: (_, _) {
                    final sigma = 5.0 * curved.value;
                    if (sigma < 0.08) return const SizedBox.expand();
                    return BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: curved,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = _filteredVehicles;
    final users = _filteredUsers;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header: CecilGo Pin + "Management"
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Row(
                children: [
                  const CecilGoLogoMark(width: 28),
                  const SizedBox(width: 10),
                  Text(
                    'Management',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0E4722),
                      letterSpacing: -0.4,
                    ),
                  ),
                  const Spacer(),
                  const AdminNotificationBellButton(),
                ],
              ),
            ),

            // 2. Floating Search Pill
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFE3EEE7)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0E0E3B20),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: Color(0xFF8C9790),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.8,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF14211A),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search vehicle, route, or driver...',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 13.8,
                            color: const Color(0xFF8C9790),
                          ),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF6B7D73),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 3. Segmented Toggle: Vehicle | User
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFDCE7DF)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A0E3B20),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentPill(
                        label: 'Vehicle',
                        icon: Icons.local_shipping_outlined,
                        selected: _segment == _ManagementSegment.vehicle,
                        onTap: () => setState(
                          () => _segment = _ManagementSegment.vehicle,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _SegmentPill(
                        label: 'User',
                        icon: Icons.groups_outlined,
                        selected: _segment == _ManagementSegment.user,
                        onTap: () => setState(
                          () => _segment = _ManagementSegment.user,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            if (_segment == _ManagementSegment.vehicle) ...[
              // 4. Status Filter Pills Row with Count Badges
              SizedBox(
                height: 38,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      for (final status in _VehicleFilterStatus.values) ...[
                        _StatusCountPill(
                          label: status.label,
                          count: _displayCountFor(status),
                          selected: _selectedFilter == status,
                          showLiveDot: status == _VehicleFilterStatus.active,
                          onTap: () => setState(() => _selectedFilter = status),
                        ),
                        if (status != _VehicleFilterStatus.values.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 5. Vehicle Management Cards List
              Expanded(
                child: vehicles.isEmpty
                    ? Center(
                        child: Text(
                          'No vehicles match your filter.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF56685E),
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(12, 2, 12, 120),
                        itemCount: vehicles.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          return _buildVehicleCard(vehicles[index]);
                        },
                      ),
              ),
            ] else ...[
              // User Filter Pills Row: All (43) | • Pending (01) | Manager (12)
              SizedBox(
                height: 38,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      for (final filter in _UserFilterStatus.values) ...[
                        _UserFilterChip(
                          label: filter.label,
                          countText: _userDisplayCountFor(filter),
                          selected: _selectedUserFilter == filter,
                          isPendingStyle: filter == _UserFilterStatus.pending,
                          onTap: () =>
                              setState(() => _selectedUserFilter = filter),
                        ),
                        if (filter != _UserFilterStatus.values.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // User Management Approval & Profile Cards List
              Expanded(
                child: users.isEmpty
                    ? Center(
                        child: Text(
                          'No users match your filter.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF56685E),
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(12, 2, 12, 120),
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _buildUserCard(users[index]);
                        },
                      ),
              ),
            ],
          ],
        ),

        // 6. Floating Dark Green Action Button (+ for Vehicle, Person+ for User)
        Positioned(
          right: 18,
          bottom: 92,
          child: Tooltip(
            message: _segment == _ManagementSegment.vehicle
                ? 'Add Vehicle'
                : 'Add User',
            child: Material(
              color: const Color(0xFF0A4A25),
              shape: const CircleBorder(),
              elevation: 5,
              shadowColor: const Color(0x4005331B),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _showAddVehicleDialog,
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: Icon(
                    _segment == _ManagementSegment.vehicle
                        ? Icons.add_rounded
                        : Icons.person_add_alt_1_outlined,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(_ManagedUser user) {
    final isPending = user.state == _UserApprovalState.pending;
    final isAdminUser = user.state == _UserApprovalState.admin;

    final badgeBg = isPending ? const Color(0xFFFEF5DC) : const Color(0xFFE8F6EC);
    final badgeFg = isPending ? const Color(0xFF9E6600) : const Color(0xFF177B3C);
    final badgeBorder =
        isPending ? const Color(0xFFF0D48A) : const Color(0xFFC5E7CE);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE3ECE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100E3B20),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top row: Avatar with corner status badge | Name + Role | Status Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: user.avatarBg,
                    child: Text(
                      user.name[0].toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: isPending
                            ? const Color(0xFFF4B740)
                            : const Color(0xFF167B3C),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.8),
                      ),
                      child: Icon(
                        isPending ? Icons.schedule_rounded : Icons.check_rounded,
                        size: 10.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.8,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF122319),
                            ),
                          ),
                        ),
                        if (!isPending) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: Color(0xFF177B3C),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F4EC),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        user.roleLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A6B38),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: badgeBorder, width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isPending) ...[
                      Icon(Icons.schedule_rounded, size: 12, color: badgeFg),
                      const SizedBox(width: 4),
                      Text(
                        'Pending Approval',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: badgeFg,
                        ),
                      ),
                    ] else if (isAdminUser) ...[
                      Icon(Icons.shield_outlined, size: 12, color: badgeFg),
                      const SizedBox(width: 4),
                      Text(
                        'Admin',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: badgeFg,
                        ),
                      ),
                    ] else ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: badgeFg,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Verified',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: badgeFg,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),

          // Contact / Audit Log row
          if (user.showAuditLog) ...[
            Row(
              children: [
                const Icon(
                  Icons.alternate_email_rounded,
                  size: 14,
                  color: Color(0xFF4F6458),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF5A6860),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _showAuditLogSheet(user),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'Audit Log >',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0E4722),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Wrap(
              spacing: 14,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: Color(0xFF1A6B38),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      user.mobile,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF283A30),
                      ),
                    ),
                  ],
                ),
                if (user.email.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.mail_outline_rounded,
                        size: 14,
                        color: Color(0xFF5A8A6A),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        user.email,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7B72),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],

          // Reject / Approve action buttons for Pending Approval users
          if (isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Material(
                  color: const Color(0xFFFDECEE),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _rejectUser(user),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Text(
                        'Reject',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB42318),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: const Color(0xFF0A4A25),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _approveUser(user),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Approve',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVehicleCard(_ManagedVehicle vehicle) {
    final statusBg = switch (vehicle.status) {
      _VehicleFilterStatus.active => const Color(0xFFEDF7EF),
      _VehicleFilterStatus.inService => const Color(0xFFFDECEC),
      _VehicleFilterStatus.idle => const Color(0xFFFEF4DA),
      _VehicleFilterStatus.all => const Color(0xFFEDF7EF),
    };
    final statusFg = switch (vehicle.status) {
      _VehicleFilterStatus.active => const Color(0xFF167B3C),
      _VehicleFilterStatus.inService => const Color(0xFFB42318),
      _VehicleFilterStatus.idle => const Color(0xFF8F5B00),
      _VehicleFilterStatus.all => const Color(0xFF167B3C),
    };
    final statusBorder = switch (vehicle.status) {
      _VehicleFilterStatus.active => const Color(0xFFDEE6B8),
      _VehicleFilterStatus.inService => const Color(0xFFF2C6C6),
      _VehicleFilterStatus.idle => const Color(0xFFEED38E),
      _VehicleFilterStatus.all => const Color(0xFFDEE6B8),
    };

    final fuelController = _fuelControllers[vehicle.plate];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE6EFE9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120E3B20),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Vehicle Header Row (tap to expand/collapse Log Fuel Fill)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(
                () => vehicle.isFuelExpanded = !vehicle.isFuelExpanded,
              );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF5EC),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    vehicle.icon,
                    color: const Color(0xFF0E4722),
                    size: 23,
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.plate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF102418),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF3F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        vehicle.typeLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4F5D55),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: statusBorder, width: 1.1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusFg,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      vehicle.status.label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: statusFg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            ),
          ),
          const SizedBox(height: 14),

          // Action Row: Edit & Assign Driver
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: Material(
                    color: const Color(0xFFEBF5EE),
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _showEditVehicleDialog(vehicle),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.edit_note_rounded,
                            size: 19,
                            color: Color(0xFF14241B),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Edit',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF14241B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: Material(
                    color: const Color(0xFF074221),
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _showAssignDriverSheet(vehicle),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.person_pin_circle_outlined,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Assign Driver',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Collapsible "Log Fuel Fill" Section (shown starting from "Log Fuel Fill" when vehicle card is clicked)
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: vehicle.isFuelExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 14),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => vehicle.isFuelExpanded = false,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_gas_station_outlined,
                                size: 18,
                                color: Color(0xFF1A6B38),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  'Log Fuel Fill',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.2,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF14241B),
                                  ),
                                ),
                              ),
                              Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F5F2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  size: 18,
                                  color: Color(0xFF56685E),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

              // Fuel Fill Form Container
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAF8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE6EFE9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'FUEL VOLUME (LITRES)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF6B7B72),
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Volume Input Pill with "LITRES" badge
                    Container(
                      height: 46,
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFE2EBE5)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: fuelController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF102418),
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isCollapsed: true,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F4E7),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'LITRES',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.2,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF167A3B),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Recent Entries (Auto-fill) Box
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE4ECE7)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 15,
                                color: Color(0xFF1D6E3B),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Recent Entries (Auto-fill)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.8,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF182A20),
                                  ),
                                ),
                              ),
                              Text(
                                'Tap to fill',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF8C9790),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0;
                              i < vehicle.recentFuelEntries.length;
                              i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 10,
                                color: Color(0xFFEDF2EE),
                              ),
                            _RecentFuelRow(
                              entry: vehicle.recentFuelEntries[i],
                              onTap: () {
                                HapticFeedback.selectionClick();
                                fuelController?.text =
                                    vehicle.recentFuelEntries[i].fillValue;
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // DATE & TIME Row
                    Row(
                      children: [
                        Expanded(
                          child: _LabeledPillDisplay(
                            label: 'DATE',
                            icon: Icons.calendar_today_outlined,
                            value: _formatDateFull(_selectedDate),
                            onTap: _pickFuelDate,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LabeledPillDisplay(
                            label: 'TIME',
                            icon: Icons.schedule_rounded,
                            value: _formatTime(_selectedTime),
                            onTap: _pickFuelTime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Save Fuel Record CTA Button
                    SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () => _saveFuelRecord(vehicle),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A3F21),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                        ),
                        label: Text(
                          'Save Fuel Record',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF144C28) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : const Color(0xFF425449),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.2,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : const Color(0xFF283A30),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCountPill extends StatelessWidget {
  const _StatusCountPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.showLiveDot = false,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final bool showLiveDot;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0A4A25) : const Color(0xFFEAF2EC),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? const Color(0xFF0A4A25)
                : const Color(0xFFDCE7DF),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLiveDot && selected) ...[
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFF8FF59E),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.2,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF283A30),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF1E6A3D)
                    : const Color(0xFFDCE7DF),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.8,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : const Color(0xFF425449),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentFuelRow extends StatelessWidget {
  const _RecentFuelRow({
    required this.entry,
    required this.onTap,
  });

  final _FuelLogEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4F0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.local_gas_station_outlined,
                size: 16,
                color: Color(0xFF4F6458),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${entry.formattedLitres} L',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF122319),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: entry.isLatest
                              ? const Color(0xFF9AF0A6)
                              : const Color(0xFFE9EEF0),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          entry.ageLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.8,
                            fontWeight: FontWeight.w700,
                            color: entry.isLatest
                                ? const Color(0xFF0A4A25)
                                : const Color(0xFF5D6A62),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    entry.dateLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.8,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF7B8C83),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              entry.isLatest ? 'Select →' : 'Select',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.8,
                fontWeight: entry.isLatest ? FontWeight.w800 : FontWeight.w600,
                color: entry.isLatest
                    ? const Color(0xFF122319)
                    : const Color(0xFF7B8C83),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledPillDisplay extends StatelessWidget {
  const _LabeledPillDisplay({
    required this.label,
    required this.icon,
    required this.value,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.2,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF6B7B72),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: const BorderSide(color: Color(0xFFE2EBE5)),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: Row(
                children: [
                  Icon(icon, size: 15, color: const Color(0xFF6B7B72)),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF182A20),
                      ),
                    ),
                  ),
                  if (onTap != null)
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: Color(0xFF6B7B72),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UserFilterChip extends StatelessWidget {
  const _UserFilterChip({
    required this.label,
    required this.countText,
    required this.selected,
    required this.onTap,
    this.isPendingStyle = false,
  });

  final String label;
  final String countText;
  final bool selected;
  final VoidCallback onTap;
  final bool isPendingStyle;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? const Color(0xFF0A4A25)
        : isPendingStyle
            ? const Color(0xFFFEF7E2)
            : Colors.white;
    final borderColor = selected
        ? const Color(0xFF0A4A25)
        : isPendingStyle
            ? const Color(0xFFF2D897)
            : const Color(0xFFDCE7DF);
    final textColor = selected
        ? Colors.white
        : isPendingStyle
            ? const Color(0xFF996300)
            : const Color(0xFF283A30);
    final badgeBg = selected
        ? const Color(0xFF1E6A3D)
        : isPendingStyle
            ? const Color(0xFFFCE6B4)
            : const Color(0xFFEFF3F0);
    final badgeText = selected
        ? Colors.white
        : isPendingStyle
            ? const Color(0xFF8F5B00)
            : const Color(0xFF5D6A62);

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor, width: 1.05),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isPendingStyle && !selected) ...[
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFD99B26),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.2,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                countText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.8,
                  fontWeight: FontWeight.w800,
                  color: badgeText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centered "Vehicles" modal dialog matching the Admin Add/Edit Vehicle popup design.
class _AddVehicleDialog extends StatefulWidget {
  const _AddVehicleDialog({
    required this.onCancel,
    required this.onSave,
    this.initialVehicle,
  });

  final _ManagedVehicle? initialVehicle;
  final VoidCallback onCancel;
  final void Function({
    required String vehicleType,
    required String plate,
    required _VehicleFilterStatus status,
    required String gpsTrackerNo,
    required String driverName,
    required String mileage,
  }) onSave;

  @override
  State<_AddVehicleDialog> createState() => _AddVehicleDialogState();
}

class _AddVehicleDialogState extends State<_AddVehicleDialog> {
  static const List<String> _defaultVehicleTypes = [
    'Cargo Truck',
    'Bulk Van',
    'Leaf Lorry',
    'Tea Carrier',
    'Pickup Truck',
  ];

  static const List<_VehicleFilterStatus> _statusOptions = [
    _VehicleFilterStatus.active,
    _VehicleFilterStatus.inService,
    _VehicleFilterStatus.idle,
  ];

  late final List<String> _vehicleTypes;
  late String _selectedType;
  late _VehicleFilterStatus _selectedStatus;
  late final TextEditingController _plateController;
  late final TextEditingController _gpsController;
  late final TextEditingController _driverController;
  late final TextEditingController _mileageController;
  String? _plateError;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialVehicle;
    _vehicleTypes = List<String>.from(_defaultVehicleTypes);
    if (existing != null && !_vehicleTypes.contains(existing.typeLabel)) {
      _vehicleTypes.insert(0, existing.typeLabel);
    }
    _selectedType = existing?.typeLabel ?? 'Cargo Truck';
    _selectedStatus = (existing != null && existing.status != _VehicleFilterStatus.all)
        ? existing.status
        : _VehicleFilterStatus.active;
    _plateController = TextEditingController(text: existing?.plate ?? 'WP-2056');
    _gpsController =
        TextEditingController(text: existing?.gpsTrackerNo ?? '39756058LOU');
    _driverController = TextEditingController(
      text: existing == null
          ? 'R.D Samarasinghe'
          : (existing.driverName == 'Unassigned' ? '' : existing.driverName),
    );
    _mileageController =
        TextEditingController(text: existing?.mileage ?? '30');
  }

  @override
  void dispose() {
    _plateController.dispose();
    _gpsController.dispose();
    _driverController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final plate = _plateController.text.trim();
    if (plate.isEmpty) {
      setState(() => _plateError = 'Enter a vehicle number plate.');
      return;
    }
    HapticFeedback.mediumImpact();
    widget.onSave(
      vehicleType: _selectedType,
      plate: plate,
      status: _selectedStatus,
      gpsTrackerNo: _gpsController.text.trim(),
      driverName: _driverController.text.trim(),
      mileage: _mileageController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = MediaQuery.sizeOf(context).height * 0.86;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 360,
            maxHeight: maxDialogHeight,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF6F0),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38052010),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Centered Title: Vehicles
                  Text(
                    'Vehicles',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0A4A25),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 1. Vehicle Type Dropdown
                  const _DialogFieldLabel('Vehicle Type'),
                  _DialogPillBox(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedType,
                        isExpanded: true,
                        isDense: true,
                        icon: const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: Color(0xFF0A4A25),
                          size: 24,
                        ),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A2920),
                        ),
                        items: [
                          for (final type in _vehicleTypes)
                            DropdownMenuItem(value: type, child: Text(type)),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedType = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. Number Plate
                  const _DialogFieldLabel('Number Plate'),
                  _DialogPillBox(
                    hasError: _plateError != null,
                    child: TextField(
                      controller: _plateController,
                      onChanged: (_) {
                        if (_plateError != null) {
                          setState(() => _plateError = null);
                        }
                      },
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A2920),
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintText: 'e.g. WP-2056',
                      ),
                    ),
                  ),
                  if (_plateError != null) ...[
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text(
                        _plateError!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFB42318),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // 3. Status Dropdown
                  const _DialogFieldLabel('Status'),
                  _DialogPillBox(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<_VehicleFilterStatus>(
                        value: _selectedStatus,
                        isExpanded: true,
                        isDense: true,
                        icon: const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: Color(0xFF0A4A25),
                          size: 24,
                        ),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A2920),
                        ),
                        items: [
                          for (final s in _statusOptions)
                            DropdownMenuItem(value: s, child: Text(s.label)),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedStatus = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4. GPS Tracker No
                  const _DialogFieldLabel('GPS Tracker No'),
                  _DialogPillBox(
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _gpsController,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A2920),
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isCollapsed: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 18,
                          color: Color(0xFF3E4F45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 5. Assigned Driver
                  const _DialogFieldLabel('Assigned Driver'),
                  _DialogPillBox(
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _driverController,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A2920),
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isCollapsed: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: Color(0xFF3E4F45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 6. Mileage
                  const _DialogFieldLabel('Mileage'),
                  _DialogPillBox(
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _mileageController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A2920),
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isCollapsed: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'KM per Litre',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF425449),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Cancel & Save Row
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: widget.onCancel,
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0A4A25),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF053B1D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: Text(
                              'Save',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogFieldLabel extends StatelessWidget {
  const _DialogFieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 5),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1B5E34),
        ),
      ),
    );
  }
}

class _DialogPillBox extends StatelessWidget {
  const _DialogPillBox({
    required this.child,
    this.hasError = false,
  });

  final Widget child;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: hasError ? const Color(0xFFD92626) : const Color(0xFFF3E8C8),
          width: 1.2,
        ),
      ),
      child: child,
    );
  }
}

enum _AddUserRoleOption {
  estateManager('Estate Manager'),
  admin('Admin'),
  driver('Driver');

  const _AddUserRoleOption(this.label);
  final String label;
}

enum _AddUserStatusOption {
  active('Active', Color(0xFF18A558)),
  pending('Pending', Color(0xFFD99B26)),
  inactive('Inactive', Color(0xFF7B8C83));

  const _AddUserStatusOption(this.label, this.dotColor);
  final String label;
  final Color dotColor;
}

/// Centered "Add New User" modal dialog that dynamically adjusts its form
/// fields when switching User Role between Estate Manager, Admin, and Driver.
class _AddUserDialog extends StatefulWidget {
  const _AddUserDialog({
    required this.onCancel,
    required this.onSave,
  });

  final VoidCallback onCancel;
  final void Function({
    required _AddUserRoleOption role,
    required String uniqueUserId,
    required String fullName,
    required String mobile,
    required String email,
    required _AddUserStatusOption status,
  }) onSave;

  @override
  State<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<_AddUserDialog> {
  _AddUserRoleOption _selectedRole = _AddUserRoleOption.estateManager;
  _AddUserStatusOption _selectedStatus = _AddUserStatusOption.active;

  final TextEditingController _userIdController =
      TextEditingController(text: 'CG-MGR-8046');
  final TextEditingController _nameController =
      TextEditingController(text: 'Dumindu Samarakoon');
  final TextEditingController _mobileController =
      TextEditingController(text: '77 123 8940');
  final TextEditingController _emailController =
      TextEditingController(text: 'DS_57@gmail.com');

  String? _userIdError;
  String? _nameError;
  String? _mobileError;

  bool get _showUniqueUserId =>
      _selectedRole == _AddUserRoleOption.estateManager ||
      _selectedRole == _AddUserRoleOption.admin;

  bool get _showMailAddress =>
      _selectedRole == _AddUserRoleOption.estateManager ||
      _selectedRole == _AddUserRoleOption.admin;

  bool get _showStatus =>
      _selectedRole == _AddUserRoleOption.admin ||
      _selectedRole == _AddUserRoleOption.driver;

  @override
  void dispose() {
    _userIdController.dispose();
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onRoleChanged(_AddUserRoleOption newRole) {
    if (newRole == _selectedRole) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedRole = newRole;
      _userIdError = null;
      _nameError = null;
      _mobileError = null;

      // Update contextual default placeholders matching the 3 role designs
      // only if the admin hasn't typed a custom value yet.
      if (newRole == _AddUserRoleOption.estateManager) {
        if (_userIdController.text.isEmpty ||
            _userIdController.text == 'CG-ADM-6093') {
          _userIdController.text = 'CG-MGR-8046';
        }
        if (_nameController.text == 'Kumar Jayakody') {
          _nameController.text = 'Dumindu Samarakoon';
        }
      } else if (newRole == _AddUserRoleOption.admin) {
        if (_userIdController.text.isEmpty ||
            _userIdController.text == 'CG-MGR-8046') {
          _userIdController.text = 'CG-ADM-6093';
        }
        if (_nameController.text == 'Kumar Jayakody') {
          _nameController.text = 'Dumindu Samarakoon';
        }
      } else if (newRole == _AddUserRoleOption.driver) {
        if (_nameController.text == 'Dumindu Samarakoon') {
          _nameController.text = 'Kumar Jayakody';
        }
      }
    });
  }

  void _handleSave() {
    final name = _nameController.text.trim();
    final mobileDigits = _mobileController.text.trim();
    final userId = _userIdController.text.trim();

    String? idErr;
    String? nameErr;
    String? mobErr;

    if (_showUniqueUserId && userId.isEmpty) {
      idErr = 'Enter a Unique User ID.';
    }
    if (name.length < 2) {
      nameErr = 'Enter the user\'s full name.';
    }
    if (mobileDigits.replaceAll(RegExp(r'\D'), '').length < 9) {
      mobErr = 'Enter a valid 9-digit mobile number.';
    }

    if (idErr != null || nameErr != null || mobErr != null) {
      setState(() {
        _userIdError = idErr;
        _nameError = nameErr;
        _mobileError = mobErr;
      });
      return;
    }

    HapticFeedback.mediumImpact();
    widget.onSave(
      role: _selectedRole,
      uniqueUserId: _showUniqueUserId ? userId : '',
      fullName: name,
      mobile: '+94 $mobileDigits',
      email: _showMailAddress ? _emailController.text.trim() : '',
      status: _showStatus ? _selectedStatus : _AddUserStatusOption.active,
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = MediaQuery.sizeOf(context).height * 0.86;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 360,
            maxHeight: maxDialogHeight,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF6F0),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38052010),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Centered Title: Add New User
                    Text(
                      'Add New User',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0A4A25),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 1. User Role Dropdown (Estate Manager | Admin | Driver)
                    const _DialogFieldLabel('User Role'),
                    _DialogPillBox(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<_AddUserRoleOption>(
                          value: _selectedRole,
                          isExpanded: true,
                          isDense: true,
                          icon: const Icon(
                            Icons.arrow_drop_down_rounded,
                            color: Color(0xFF0A4A25),
                            size: 24,
                          ),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A2920),
                          ),
                          items: [
                            for (final role in _AddUserRoleOption.values)
                              DropdownMenuItem(
                                value: role,
                                child: Text(role.label),
                              ),
                          ],
                          onChanged: (val) {
                            if (val != null) _onRoleChanged(val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Unique User ID (Estate Manager & Admin only)
                    if (_showUniqueUserId) ...[
                      const _DialogFieldLabel('Unique User ID'),
                      _DialogPillBox(
                        hasError: _userIdError != null,
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _userIdController,
                                onChanged: (_) {
                                  if (_userIdError != null) {
                                    setState(() => _userIdError = null);
                                  }
                                },
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A2920),
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  isCollapsed: true,
                                  hintText:
                                      _selectedRole == _AddUserRoleOption.admin
                                          ? 'CG-ADM-6093'
                                          : 'CG-MGR-8046',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Tooltip(
                              message: 'Copy User ID',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: _userIdController.text.trim(),
                                    ),
                                  );
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(2),
                                  child: Icon(
                                    Icons.qr_code_scanner_rounded,
                                    size: 18,
                                    color: Color(0xFF3E4F45),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_userIdError != null) ...[
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Text(
                            _userIdError!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFB42318),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                    ],

                    // 3. Full Name (All roles)
                    const _DialogFieldLabel('Full Name'),
                    _DialogPillBox(
                      hasError: _nameError != null,
                      child: TextField(
                        controller: _nameController,
                        onChanged: (_) {
                          if (_nameError != null) {
                            setState(() => _nameError = null);
                          }
                        },
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A2920),
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          hintText: 'Enter full name',
                        ),
                      ),
                    ),
                    if (_nameError != null) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          _nameError!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFB42318),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // 4. Mobile Number (+94 | digits + phone icon — All roles)
                    const _DialogFieldLabel('Mobile Number'),
                    _DialogPillBox(
                      hasError: _mobileError != null,
                      child: Row(
                        children: [
                          Text(
                            '+94',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1D4D2E),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 1.2,
                            height: 16,
                            color: const Color(0xFF9AD0A8),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _mobileController,
                              keyboardType: TextInputType.phone,
                              onChanged: (_) {
                                if (_mobileError != null) {
                                  setState(() => _mobileError = null);
                                }
                              },
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1A2920),
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isCollapsed: true,
                                hintText: '77 123 8940',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.phone_android_rounded,
                            size: 18,
                            color: Color(0xFF1B5E34),
                          ),
                        ],
                      ),
                    ),
                    if (_mobileError != null) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          _mobileError!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFB42318),
                          ),
                        ),
                      ),
                    ],

                    // 5. Mail address (Estate Manager & Admin only)
                    if (_showMailAddress) ...[
                      const SizedBox(height: 12),
                      const _DialogFieldLabel('Mail address'),
                      _DialogPillBox(
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A2920),
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            hintText: 'name@cecilgo.lk',
                          ),
                        ),
                      ),
                    ],

                    // 6. Status Dropdown with colored dot (Admin & Driver only)
                    if (_showStatus) ...[
                      const SizedBox(height: 12),
                      const _DialogFieldLabel('Status'),
                      _DialogPillBox(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<_AddUserStatusOption>(
                            value: _selectedStatus,
                            isExpanded: true,
                            isDense: true,
                            icon: const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: Color(0xFF0A4A25),
                              size: 24,
                            ),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A2920),
                            ),
                            items: [
                              for (final s in _AddUserStatusOption.values)
                                DropdownMenuItem(
                                  value: s,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: s.dotColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(s.label),
                                    ],
                                  ),
                                ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedStatus = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

                    // Cancel & Save Row
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: widget.onCancel,
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0A4A25),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _handleSave,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF053B1D),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: Text(
                                'Save',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
