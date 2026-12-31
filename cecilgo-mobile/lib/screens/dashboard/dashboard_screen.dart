import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/auth_models.dart';
import '../../models/fleet_preview_models.dart';
import '../../services/auth_service.dart';
import '../../theme/cecilgo_colors.dart';
import '../../theme/cecilgo_routes.dart';
import '../../widgets/cecilgo_logo_mark_welcomescreen.dart';
import '../../widgets/dashboard/admin_location_map_view.dart';
import '../../widgets/dashboard/admin_notification_bell_button.dart';
import '../../widgets/dashboard/admin_profile_view.dart';
import '../../widgets/dashboard/admin_reports_history_view.dart';
import '../../widgets/dashboard/admin_vehicle_management_view.dart';
import '../../widgets/dashboard/cecilgo_floating_bottom_bar.dart';
import '../../widgets/dashboard/dashboard_fleet_cards.dart';
import '../Startup, login and choosing screens/getstarted/welcome_screen.dart';

/// Post-login Fleet Command Dashboard for Cecilyan Tea Factory Managers & Admins.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    this.authService,
    this.initialTab = CecilGoNavTab.home,
  });

  final CecilGoUser user;
  final AuthService? authService;
  final CecilGoNavTab initialTab;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _selectedTab;
  FleetVehicleStatus? _fleetFilter;
  String _searchQuery = '';
  bool _isLoggingOut = false;

  late List<FleetAlertItem> _alerts;
  final TextEditingController _searchController = TextEditingController();

  AuthService get _authService => widget.authService ?? AuthService.instance;

  bool get _isAdmin => widget.user.role.toLowerCase() == 'admin';

  static const int _reportsTabIndex = 3;
  static const int _profileTabIndex = 4;

  @override
  void initState() {
    super.initState();
    _selectedTab = switch (widget.initialTab) {
      CecilGoNavTab.home => 0,
      CecilGoNavTab.map => 1,
      CecilGoNavTab.vehicle || CecilGoNavTab.drivers => 2,
      CecilGoNavTab.reports => 3,
      CecilGoNavTab.profile => 4,
    };
    _alerts = List<FleetAlertItem>.from(CecilGoSampleFleet.alerts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  String get _roleBadgeLabel => _isAdmin ? 'Admin' : 'Manager';

  int get _unreadAlertCount => _alerts.where((a) => !a.isRead).length;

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

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildOverviewTab(),
      _buildLiveMapTab(),
      _buildFleetTab(),
      const AdminReportsHistoryView(),
      AdminProfileView(
        user: widget.user,
        onLogout: _handleLogout,
        isLoggingOut: _isLoggingOut,
      ),
    ];

    return CecilGoSectionScaffold(
      selectedIndex: _selectedTab.clamp(0, pages.length - 1),
      onItemSelected: _selectTab,
      unreadAlertsCount: _unreadAlertCount,
      isAdmin: _isAdmin,
      body: IndexedStack(
        index: _selectedTab.clamp(0, pages.length - 1),
        children: pages,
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
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Brand Header shared across Admin & Manager Home
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                const CecilGoLogoMark(width: 28),
                const SizedBox(width: 10),
                Text(
                  'CecilGo',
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
                  color: const Color(0xFFFEF3D6),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFE7C470)),
                ),
                child: Text(
                  _roleBadgeLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF8A5800),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _selectTab(_profileTabIndex),
                borderRadius: BorderRadius.circular(999),
                child: Tooltip(
                  message: 'Open Profile',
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
                  '$movingCount vehicles in transit  â€¢  $idlingCount idling alert active',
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
                  onTap: () => _selectTab(_reportsTabIndex),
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
                    _fleetFilter = FleetVehicleStatus.moving;
                    _selectedTab = 2;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardKpiCard(
                  title: 'Unread Alerts',
                  value: '$_unreadAlertCount',
                  subtitle: 'Admin oversight',
                  icon: Icons.notifications_active_outlined,
                  iconBg: const Color(0xFFFDE8E8),
                  iconColor: const Color(0xFFB42318),
                  onTap: () => _selectTab(_reportsTabIndex),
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
                onPressed: () => _selectTab(2),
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
  // TAB 1: LIVE MAP / ADMIN & MANAGER LOCATION VIEW
  // ---------------------------------------------------------------------------
  Widget _buildLiveMapTab() {
    return const AdminLocationMapView();
  }

  // ---------------------------------------------------------------------------
  // TAB 2: MANAGEMENT (ADMIN VEHICLE MANAGEMENT / MANAGER FLEET VEHICLES)
  // ---------------------------------------------------------------------------
  Widget _buildFleetTab() {
    if (_isAdmin) {
      return const AdminVehicleManagementView();
    }

    final items = _filteredVehicles;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CecilGoLogoMark(width: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Fleet Vehicles & Drivers',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0E4722),
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const AdminNotificationBellButton(),
            ],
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
