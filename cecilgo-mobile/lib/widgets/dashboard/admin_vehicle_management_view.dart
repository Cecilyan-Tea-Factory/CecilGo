import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_routes.dart';
import '../cecilgo_logo_mark_welcomescreen.dart';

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
    this.isFuelExpanded = false,
  });

  final String plate;
  final String typeLabel;
  final _VehicleFilterStatus status;
  String driverName;
  final IconData icon;
  final List<_FuelLogEntry> recentFuelEntries;
  bool isFuelExpanded;
}

class _ManagedUser {
  const _ManagedUser({
    required this.name,
    required this.userId,
    required this.roleLabel,
    required this.mobile,
    required this.isActive,
  });

  final String name;
  final String userId;
  final String roleLabel;
  final String mobile;
  final bool isActive;
}

/// Admin Management Screen (Vehicle & User toggle, status filter pills,
/// expandable "Log Fuel Fill" card, and floating '+' action button).
class AdminVehicleManagementView extends StatefulWidget {
  const AdminVehicleManagementView({super.key});

  @override
  State<AdminVehicleManagementView> createState() =>
      _AdminVehicleManagementViewState();
}

class _AdminVehicleManagementViewState
    extends State<AdminVehicleManagementView> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, TextEditingController> _fuelControllers = {};

  _ManagementSegment _segment = _ManagementSegment.vehicle;
  _VehicleFilterStatus _selectedFilter = _VehicleFilterStatus.active;
  String _searchQuery = '';

  final String _selectedDate = 'Oct 24, 2024';
  final String _selectedTime = '08:30 AM';

  late final List<_ManagedVehicle> _vehicles;

  static const List<String> _availableDrivers = [
    'Ruwan J.',
    'Nimal B.',
    'Saman K.',
    'Kasun P.',
    'Chamara D.',
  ];

  static const List<_ManagedUser> _sampleUsers = [
    _ManagedUser(
      name: 'Ruwan Jayasinghe',
      userId: 'MGR-40',
      roleLabel: 'Manager',
      mobile: '+94 77 302 6618',
      isActive: true,
    ),
    _ManagedUser(
      name: 'Nimal Bandara',
      userId: 'MGR-41',
      roleLabel: 'Manager',
      mobile: '+94 77 412 8890',
      isActive: true,
    ),
    _ManagedUser(
      name: 'Saman Kumara',
      userId: 'VWR-12',
      roleLabel: 'Viewer',
      mobile: '+94 71 884 2201',
      isActive: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _vehicles = [
      _ManagedVehicle(
        plate: 'WP-2081',
        typeLabel: 'Cargo Truck',
        status: _VehicleFilterStatus.active,
        driverName: 'Ruwan J.',
        icon: Icons.local_shipping_outlined,
        isFuelExpanded: true,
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

  List<_ManagedUser> get _filteredUsers {
    if (_searchQuery.trim().isEmpty) return _sampleUsers;
    final q = _searchQuery.trim().toLowerCase();
    return _sampleUsers.where((u) {
      return u.name.toLowerCase().contains(q) ||
          u.userId.toLowerCase().contains(q) ||
          u.roleLabel.toLowerCase().contains(q);
    }).toList();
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
            ageLabel: 'Just now',
            dateLabel: 'Oct 24',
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
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _segment == _ManagementSegment.vehicle
                ? 'New Vehicle registration form coming soon.'
                : 'New User creation form coming soon.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF074221),
          behavior: SnackBarBehavior.floating,
        ),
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
              // User Management Tab Content
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 120),
                  itemCount: users.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE0ECE4)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0B0E3B20),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: const Color(0xFFE9F5EC),
                            child: Text(
                              user.name[0],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0E4722),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF122319),
                                  ),
                                ),
                                Text(
                                  '${user.userId}  •  ${user.mobile}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF56685E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7F5EA),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              user.roleLabel,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF177A3B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),

        // 6. Floating Dark Green '+' Button above Bottom Navigation Bar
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
                child: const SizedBox(
                  width: 54,
                  height: 54,
                  child: Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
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
          // Top Vehicle Header Row
          Row(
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
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                'Editing ${vehicle.plate} (${vehicle.typeLabel})',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: const Color(0xFF074221),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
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

          // Collapsible "Log Fuel Fill" Section
          if (vehicle.isFuelExpanded || vehicle.plate == 'WP-2081') ...[
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(
                  () => vehicle.isFuelExpanded = !vehicle.isFuelExpanded,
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
                      child: Icon(
                        vehicle.isFuelExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: const Color(0xFF56685E),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (vehicle.isFuelExpanded) ...[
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
                            value: _selectedDate,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LabeledPillDisplay(
                            label: 'TIME',
                            icon: Icons.schedule_rounded,
                            value: _selectedTime,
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
          ],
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
  });

  final String label;
  final IconData icon;
  final String value;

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
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFE2EBE5)),
          ),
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
            ],
          ),
        ),
      ],
    );
  }
}
