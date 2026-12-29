import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/auth_models.dart';
import '../../models/fleet_preview_models.dart';
import '../../services/auth_service.dart';
import '../../theme/cecilgo_colors.dart';
import '../../theme/cecilgo_routes.dart';
import '../../widgets/dashboard/cecilgo_floating_bottom_bar.dart';
import '../../widgets/dashboard/dashboard_fleet_cards.dart';
import '../Startup, login and choosing screens/getstarted/welcome_screen.dart';

/// Post-login Fleet Command Dashboard for Cecilyan Tea Factory Managers & Admins.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    this.authService,
  });

  final CecilGoUser user;
  final AuthService? authService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTab = 0;
  FleetVehicleStatus? _fleetFilter;
  String _searchQuery = '';
  int _selectedMapVehicleIndex = 0;
  bool _isLoggingOut = false;

  late List<FleetAlertItem> _alerts;
  final TextEditingController _searchController = TextEditingController();

  AuthService get _authService => widget.authService ?? AuthService.instance;

  bool get _isAdmin => widget.user.role.toLowerCase() == 'admin';

  @override
  void initState() {
    super.initState();
    _alerts = List<FleetAlertItem>.from(CecilGoSampleFleet.alerts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    setState(() => _selectedTab = index);
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String get _roleBadgeLabel {
    final role = widget.user.role;
    if (role.isEmpty) return 'Manager';
    return role[0].toUpperCase() + role.substring(1).toLowerCase();
  }

  int get _unreadAlertCount => _alerts.where((a) => !a.isRead).length;

  List<FleetVehicleSummary> get _filteredVehicles {
    return CecilGoSampleFleet.vehicles.where((v) {
      if (_fleetFilter != null && v.status != _fleetFilter) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        return v.registrationNumber.toLowerCase().contains(q) ||
            v.driverName.toLowerCase().contains(q) ||
            v.routeName.toLowerCase().contains(q) ||
            v.model.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      await _authService.logout();
    } catch (_) {
      // Session is cleared locally even if network fails.
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      CecilGoRoutes.slideFade(const WelcomeScreen()),
      (route) => false,
    );
  }

  void _showAccountSheet() {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'Dismiss Account Details',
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
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF05331B),
                        child: Text(
                          widget.user.fullName.isNotEmpty
                              ? widget.user.fullName[0].toUpperCase()
                              : 'C',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.user.fullName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0E2919),
                              ),
                            ),
                            Text(
                              '$_roleBadgeLabel  •  ${widget.user.userId}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF4F6458),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F9F6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE0ECE4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.phone_android_rounded,
                          size: 18,
                          color: CecilGoColors.forestPin,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          widget.user.mobile,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF102A1B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _handleLogout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB42318),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: Text(
                        'Log Out of Shift',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CecilGoColors.mintBackgroundTop,
      extendBody: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              CecilGoColors.mintBackgroundTop,
              CecilGoColors.mintBackgroundBottom,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: IndexedStack(
                index: _selectedTab,
                children: [
                  _buildOverviewTab(),
                  _buildLiveMapTab(),
                  _buildFleetTab(),
                  _buildDriversTab(),
                  _buildReportsAndAlertsTab(),
                  _buildProfileTab(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CecilGoFloatingBottomBar(
        selectedIndex: _selectedTab,
        onItemSelected: _selectTab,
        unreadAlertsCount: _unreadAlertCount,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 0: OVERVIEW
  // ---------------------------------------------------------------------------
  Widget _buildOverviewTab() {
    final movingCount = CecilGoSampleFleet.vehicles
        .where((v) => v.status == FleetVehicleStatus.moving)
        .length;
    final idlingCount = CecilGoSampleFleet.vehicles
        .where((v) => v.status == FleetVehicleStatus.idling)
        .length;
    final totalCount = CecilGoSampleFleet.vehicles.length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Header: Greeting + Role Badge + Profile Action
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_greeting,',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4C6256),
                      ),
                    ),
                    Text(
                      widget.user.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0E2919),
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _isAdmin
                      ? const Color(0xFFFEF3D6)
                      : const Color(0xFFD8F3E0),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _isAdmin
                        ? const Color(0xFFE7C470)
                        : const Color(0xFFA9DFB8),
                  ),
                ),
                child: Text(
                  _roleBadgeLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: _isAdmin
                        ? const Color(0xFF8A5800)
                        : const Color(0xFF0F4A27),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _showAccountSheet,
                borderRadius: BorderRadius.circular(999),
                child: Tooltip(
                  message: 'Account & Logout',
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFD2E4D8)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x120E3B20),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Color(0xFF0F3D22),
                      size: 21,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hero Evergreen Command Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF05331B),
                  Color(0xFF0E4A29),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: CecilGoColors.buttonBorderGold.withValues(alpha: 0.55),
                width: 1.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2A05331B),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF8FF59E),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.sensors_rounded,
                            size: 13,
                            color: Color(0xFF0A4722),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '4G LIVE',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0A4722),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.user.userId,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE7C278),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Cecilyan Tea Factory Fleet',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$movingCount vehicles in transit  •  $idlingCount idling alert active',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFCBE6D4),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _selectedTab = 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF05331B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    icon: const Icon(Icons.my_location_rounded, size: 17),
                    label: Text(
                      'Open Live Map',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2x2 KPI Grid
          Row(
            children: [
              Expanded(
                child: DashboardKpiCard(
                  title: 'In Transit',
                  value: '$movingCount',
                  subtitle: 'Active GPS feed',
                  icon: Icons.navigation_rounded,
                  iconBg: const Color(0xFFDFF6E6),
                  iconColor: const Color(0xFF0F6B35),
                  onTap: () => setState(() {
                    _fleetFilter = FleetVehicleStatus.moving;
                    _selectedTab = 2;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardKpiCard(
                  title: 'Idling Alert',
                  value: '$idlingCount',
                  subtitle: '> 15 min threshold',
                  icon: Icons.timer_outlined,
                  iconBg: const Color(0xFFFEF3D6),
                  iconColor: const Color(0xFF9E6600),
                  onTap: () => _selectTab(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DashboardKpiCard(
                  title: 'Total Fleet',
                  value: '$totalCount',
                  subtitle: 'Registered units',
                  icon: Icons.local_shipping_outlined,
                  iconBg: const Color(0xFFE7F2EC),
                  iconColor: CecilGoColors.forestPin,
                  onTap: () => setState(() {
                    _fleetFilter = null;
                    _selectedTab = 2;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardKpiCard(
                  title: 'Unread Alerts',
                  value: '$_unreadAlertCount',
                  subtitle: _isAdmin ? 'Admin oversight' : 'Shift monitor',
                  icon: Icons.notifications_active_outlined,
                  iconBg: const Color(0xFFFDE8E8),
                  iconColor: const Color(0xFFB42318),
                  onTap: () => _selectTab(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Active Fleet Section Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Live Collection Fleet',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0E2919),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _fleetFilter = null;
                  _selectedTab = 2;
                }),
                child: Text(
                  'View All',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: CecilGoColors.forestPin,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          for (final vehicle in CecilGoSampleFleet.vehicles.take(3)) ...[
            DashboardVehicleCard(
              vehicle: vehicle,
              onTap: () => showVehicleDetailSheet(context, vehicle),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: LIVE MAP PREVIEW
  // ---------------------------------------------------------------------------
  Widget _buildLiveMapTab() {
    final vehicles = CecilGoSampleFleet.vehicles;
    final selected = vehicles[_selectedMapVehicleIndex];

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Live Fleet Map',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0E2919),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF8FF59E),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'GPS Ready',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0A4722),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tap any vehicle pin to inspect live telemetry',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF56685E),
            ),
          ),
          const SizedBox(height: 14),

          // Interactive Estate Map Preview Card
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFD5E6DC)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x140E3B20),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _EstateMapGridPainter(),
                          ),
                        ),
                        // Factory HQ Pin
                        Positioned(
                          left: constraints.maxWidth * 0.44,
                          top: constraints.maxHeight * 0.14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF05331B),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.factory_rounded,
                                  size: 13,
                                  color: Color(0xFFE7C278),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Cecilyan Factory',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Interactive Vehicle Pins
                        for (var i = 0; i < vehicles.length; i++)
                          Positioned(
                            left: (constraints.maxWidth * vehicles[i].mapX - 20)
                                .clamp(8.0, constraints.maxWidth - 48),
                            top: (constraints.maxHeight * vehicles[i].mapY - 20)
                                .clamp(44.0, constraints.maxHeight - 48),
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedMapVehicleIndex = i);
                              },
                              child: Container(
                                width: _selectedMapVehicleIndex == i ? 42 : 34,
                                height: _selectedMapVehicleIndex == i ? 42 : 34,
                                decoration: BoxDecoration(
                                  color: _selectedMapVehicleIndex == i
                                      ? const Color(0xFF05331B)
                                      : Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: vehicles[i].status.dotColor,
                                    width: 2.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x280E3B20),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.local_shipping_rounded,
                                  size: _selectedMapVehicleIndex == i ? 20 : 16,
                                  color: _selectedMapVehicleIndex == i
                                      ? Colors.white
                                      : const Color(0xFF0F3D22),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Selected Vehicle Telemetry Card
          DashboardVehicleCard(
            vehicle: selected,
            onTap: () => showVehicleDetailSheet(context, selected),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: FLEET LIST & SEARCH
  // ---------------------------------------------------------------------------
  Widget _buildFleetTab() {
    final items = _filteredVehicles;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Fleet Vehicles & Drivers',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0E2919),
            ),
          ),
          const SizedBox(height: 12),

          // Search pill input
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFD5E6DC)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: Color(0xFF56685E),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF14211A),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search plate, driver, or route...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: const Color(0xFF7B8B82),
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
          const SizedBox(height: 10),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipPill(
                  label: 'All',
                  selected: _fleetFilter == null,
                  onTap: () => setState(() => _fleetFilter = null),
                ),
                for (final status in FleetVehicleStatus.values) ...[
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: status.label,
                    selected: _fleetFilter == status,
                    onTap: () => setState(() => _fleetFilter = status),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: items.isEmpty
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
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final vehicle = items[index];
                      return DashboardVehicleCard(
                        vehicle: vehicle,
                        onTap: () => showVehicleDetailSheet(context, vehicle),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: DRIVERS & SHIFT ASSIGNMENTS (M3 PREVIEW)
  // ---------------------------------------------------------------------------
  Widget _buildDriversTab() {
    final assignedVehicles = CecilGoSampleFleet.vehicles
        .where((v) => v.driverName != 'Unassigned')
        .toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Assigned Drivers',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0E2919),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Active shift assignments across Cecilyan Tea Factory divisions',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF56685E),
            ),
          ),
          const SizedBox(height: 14),
          for (final vehicle in assignedVehicles) ...[
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () => showVehicleDetailSheet(context, vehicle),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFDCEAE1)),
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
                        backgroundColor: const Color(0xFFE7F5EC),
                        child: Text(
                          vehicle.driverName.isNotEmpty
                              ? vehicle.driverName[0].toUpperCase()
                              : 'D',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: CecilGoColors.forestPin,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.driverName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0E2919),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${vehicle.registrationNumber}  •  ${vehicle.driverPhone}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF56685E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: vehicle.status.badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          vehicle.status == FleetVehicleStatus.parked
                              ? 'Standby'
                              : 'On Shift',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: vehicle.status.badgeText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: REPORTS & FLEET ALERTS (M7 PREVIEW)
  // ---------------------------------------------------------------------------
  Widget _buildReportsAndAlertsTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Reports & Alerts',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0E2919),
                  ),
                ),
              ),
              if (_unreadAlertCount > 0)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _alerts = _alerts
                          .map((a) => a.copyWith(isRead: true))
                          .toList();
                    });
                  },
                  child: Text(
                    'Mark all read',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: CecilGoColors.forestPin,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Today's Operational Summary Strip
          Row(
            children: [
              Expanded(
                child: DashboardKpiCard(
                  title: 'Distance Today',
                  value: '184 km',
                  subtitle: 'Across 4 routes',
                  icon: Icons.timeline_rounded,
                  iconBg: const Color(0xFFDFF6E6),
                  iconColor: const Color(0xFF0F6B35),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardKpiCard(
                  title: 'Avg Fleet Speed',
                  value: '41 km/h',
                  subtitle: 'Normal transit',
                  icon: Icons.speed_rounded,
                  iconBg: const Color(0xFFFEF3D6),
                  iconColor: const Color(0xFF9E6600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Text(
            'Recent Fleet Alerts',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0E2919),
            ),
          ),
          const SizedBox(height: 10),

          for (final alert in _alerts) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: alert.isRead
                      ? const Color(0xFFDCEAE1)
                      : alert.severity.fg.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: alert.severity.bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      alert.severity.icon,
                      color: alert.severity.fg,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                alert.title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.8,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0E2919),
                                ),
                              ),
                            ),
                            Text(
                              alert.timestamp,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF6B7D73),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF4C5E54),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          alert.vehicleReg,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: CecilGoColors.forestPin,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 5: PROFILE & SESSION SETTINGS
  // ---------------------------------------------------------------------------
  Widget _buildProfileTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Account Profile',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0E2919),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFDCEAE1)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D0E3B20),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: const Color(0xFF05331B),
                  child: Text(
                    widget.user.fullName.isNotEmpty
                        ? widget.user.fullName[0].toUpperCase()
                        : 'C',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.user.fullName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0E2919),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_roleBadgeLabel  •  ${widget.user.userId}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: CecilGoColors.forestPin,
                  ),
                ),
                const SizedBox(height: 16),
                _ProfileInfoRow(
                  icon: Icons.badge_outlined,
                  label: 'User ID',
                  value: widget.user.userId,
                ),
                const SizedBox(height: 8),
                _ProfileInfoRow(
                  icon: Icons.phone_android_rounded,
                  label: 'Registered Mobile',
                  value: widget.user.mobile,
                ),
                const SizedBox(height: 8),
                _ProfileInfoRow(
                  icon: Icons.verified_user_outlined,
                  label: 'Access Role',
                  value: _roleBadgeLabel,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isLoggingOut ? null : _handleLogout,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB42318),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(
                _isLoggingOut ? 'Signing Out...' : 'Log Out of Shift',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F9F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0ECE4)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: CecilGoColors.forestPin),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF5D7065),
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF102A1B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF05331B) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? const Color(0xFF05331B) : const Color(0xFFD2E4D8),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF3E5246),
          ),
        ),
      ),
    );
  }
}

/// Vector estate road & topographic grid painter for the Live Map preview tab.
class _EstateMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF1F9F4);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = const Color(0xFFDCECE2)
      ..strokeWidth = 1;

    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Estate collection routes
    final primaryRoute = Path()
      ..moveTo(size.width * 0.14, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.45,
        size.width * 0.56,
        size.height * 0.22,
      );

    final secondaryRoute = Path()
      ..moveTo(size.width * 0.84, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.62,
        size.height * 0.52,
        size.width * 0.56,
        size.height * 0.22,
      );

    canvas.drawPath(
      primaryRoute,
      Paint()
        ..color = CecilGoColors.forestPin.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      secondaryRoute,
      Paint()
        ..color = CecilGoColors.goldRoute.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
