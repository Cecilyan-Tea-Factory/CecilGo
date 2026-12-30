import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/fleet_preview_models.dart';
import '../cecilgo_logo_mark_welcomescreen.dart';
import 'admin_notification_bell_button.dart';
import 'dashboard_fleet_cards.dart';

/// Sector filter buckets shown in the Admin Location top pill row.
enum AdminMapSector {
  all('All Active'),
  highland('Highland Sector'),
  factoryYard('Factory Yard');

  const AdminMapSector(this.label);
  final String label;
}

/// Telemetry record for each vehicle marker on the Admin Location Map.
class AdminMapVehiclePin {
  const AdminMapVehiclePin({
    required this.code,
    required this.registrationNumber,
    required this.model,
    required this.driverName,
    required this.driverPhone,
    required this.locationRoad,
    required this.routeName,
    required this.distanceKm,
    required this.fuelConsumptionLiters,
    required this.ignitionOn,
    required this.statusLabel,
    required this.fleetStatus,
    required this.speedKmh,
    required this.fuelPercent,
    required this.sector,
    required this.mapX,
    required this.mapY,
    required this.markerIcon,
    required this.avatarBg,
  });

  final String code;
  final String registrationNumber;
  final String model;
  final String driverName;
  final String driverPhone;
  final String locationRoad;
  final String routeName;
  final int distanceKm;
  final String fuelConsumptionLiters;
  final bool ignitionOn;
  final String statusLabel;
  final FleetVehicleStatus fleetStatus;
  final int speedKmh;
  final int fuelPercent;
  final AdminMapSector sector;
  final double mapX;
  final double mapY;
  final IconData markerIcon;
  final Color avatarBg;

  FleetVehicleSummary toFleetSummary() {
    return FleetVehicleSummary(
      registrationNumber: registrationNumber,
      model: model,
      driverName: driverName,
      driverPhone: driverPhone,
      routeName: routeName,
      status: fleetStatus,
      speedKmh: speedKmh,
      lastUpdated: 'Just now',
      fuelPercent: fuelPercent,
      mapX: mapX,
      mapY: mapY,
    );
  }
}

/// Live Location & Fleet Telemetry Map Screen for Admin and Manager roles
/// matching the CecilGo highland tea-sector tracking UI.
class AdminLocationMapView extends StatefulWidget {
  const AdminLocationMapView({super.key, this.isAdmin = true});

  final bool isAdmin;

  @override
  State<AdminLocationMapView> createState() => _AdminLocationMapViewState();
}

class _AdminLocationMapViewState extends State<AdminLocationMapView>
    with TickerProviderStateMixin {
  static const List<AdminMapVehiclePin> _allPins = [
    AdminMapVehiclePin(
      code: 'VC-401',
      registrationNumber: 'WP-4901',
      model: 'Isuzu ELF Leaf Carrier',
      driverName: 'Ruwan J.',
      driverPhone: '+94 77 302 6618',
      locationRoad: 'Kalawana Rd',
      routeName: 'Gampola - Nuwara Eliya Hwy -> Cecilyan Factory',
      distanceKm: 42,
      fuelConsumptionLiters: '2.45 L',
      ignitionOn: true,
      statusLabel: 'IN TRANSIT',
      fleetStatus: FleetVehicleStatus.moving,
      speedKmh: 38,
      fuelPercent: 78,
      sector: AdminMapSector.highland,
      mapX: 0.54,
      mapY: 0.55,
      markerIcon: Icons.local_shipping_rounded,
      avatarBg: Color(0xFF1F5D37),
    ),
    AdminMapVehiclePin(
      code: 'VC-201',
      registrationNumber: 'SG LB-4821',
      model: 'Tata LPT 909 Truck',
      driverName: 'Nimal B.',
      driverPhone: '+94 77 412 8890',
      locationRoad: 'Pedro Tea Trail',
      routeName: 'Single Tree Hill -> Factory Weighbridge',
      distanceKm: 29,
      fuelConsumptionLiters: '1.90 L',
      ignitionOn: true,
      statusLabel: 'IN TRANSIT',
      fleetStatus: FleetVehicleStatus.moving,
      speedKmh: 34,
      fuelPercent: 82,
      sector: AdminMapSector.highland,
      mapX: 0.28,
      mapY: 0.53,
      markerIcon: Icons.local_shipping_outlined,
      avatarBg: Color(0xFF285F40),
    ),
    AdminMapVehiclePin(
      code: 'VC-105',
      registrationNumber: 'WP NC-7715',
      model: 'Mitsubishi Canter',
      driverName: 'Saman K.',
      driverPhone: '+94 71 884 2201',
      locationRoad: 'Tea Factory Access',
      routeName: 'Factory Dispatch Yard -> Fuel Bay',
      distanceKm: 18,
      fuelConsumptionLiters: '1.15 L',
      ignitionOn: true,
      statusLabel: 'IDLING',
      fleetStatus: FleetVehicleStatus.idling,
      speedKmh: 0,
      fuelPercent: 54,
      sector: AdminMapSector.factoryYard,
      mapX: 0.75,
      mapY: 0.34,
      markerIcon: Icons.local_gas_station_rounded,
      avatarBg: Color(0xFF3A6A42),
    ),
    AdminMapVehiclePin(
      code: 'VC-303',
      registrationNumber: 'SG KA-3092',
      model: 'Estate Leaf Tractor',
      driverName: 'Kasun P.',
      driverPhone: '+94 76 551 0934',
      locationRoad: 'Highland Valley Rd',
      routeName: 'Highland Valley -> Collection Point 3',
      distanceKm: 14,
      fuelConsumptionLiters: '1.60 L',
      ignitionOn: true,
      statusLabel: 'ACTIVE',
      fleetStatus: FleetVehicleStatus.moving,
      speedKmh: 22,
      fuelPercent: 88,
      sector: AdminMapSector.highland,
      mapX: 0.76,
      mapY: 0.73,
      markerIcon: Icons.agriculture_rounded,
      avatarBg: Color(0xFF1A4E31),
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  final TransformationController _mapTransformController =
      TransformationController();
  late final AnimationController _movementController;
  late final AnimationController _cameraController;
  Animation<Matrix4>? _cameraAnimation;
  AdminMapSector _selectedSector = AdminMapSector.all;
  String? _selectedCode;
  String _searchQuery = '';
  bool _satelliteLayer = false;
  bool _isLiveAnimating = true;
  Size _lastMapViewportSize = Size.zero;

  static const Map<String, List<Offset>> _movingRoutes = {
    'VC-401': [
      Offset(0.46, 0.50),
      Offset(0.56, 0.55),
      Offset(0.64, 0.49),
      Offset(0.58, 0.44),
      Offset(0.46, 0.50),
    ],
    'VC-201': [
      Offset(0.20, 0.50),
      Offset(0.30, 0.54),
      Offset(0.38, 0.59),
      Offset(0.28, 0.62),
      Offset(0.20, 0.50),
    ],
    'VC-303': [
      Offset(0.68, 0.72),
      Offset(0.77, 0.73),
      Offset(0.82, 0.65),
      Offset(0.74, 0.64),
      Offset(0.68, 0.72),
    ],
  };

  static const Map<String, Color> _routeColors = {
    'VC-401': Color(0xFF0A7E3E),
    'VC-201': Color(0xFF1E78D6),
    'VC-303': Color(0xFFD97706),
  };

  bool get _isFlutterTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    _movementController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    if (!_isFlutterTestBinding) {
      _movementController.repeat();
    }
    _cameraController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(() {
        final anim = _cameraAnimation;
        if (anim != null) {
          _mapTransformController.value = anim.value;
        }
      });
  }

  @override
  void dispose() {
    _cameraController.dispose();
    _movementController.dispose();
    _mapTransformController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _animateCameraTo(Matrix4 target) {
    _cameraController.stop();
    _cameraAnimation = Matrix4Tween(
      begin: _mapTransformController.value.clone(),
      end: target,
    ).animate(
      CurvedAnimation(
        parent: _cameraController,
        curve: Curves.easeOutCubic,
      ),
    );
    _cameraController.forward(from: 0);
  }

  void _zoomBy(double factor) {
    if (_lastMapViewportSize.isEmpty) return;
    HapticFeedback.selectionClick();
    final current = _mapTransformController.value;
    final currentScale = current.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(0.9, 3.0);
    if ((targetScale - currentScale).abs() < 0.01) return;

    final ratio = targetScale / currentScale;
    final cx = _lastMapViewportSize.width / 2;
    final cy = _lastMapViewportSize.height / 2;

    final focalDelta = Matrix4.translationValues(cx, cy, 0)
      ..scaleByDouble(ratio, ratio, 1.0, 1.0)
      ..translateByDouble(-cx, -cy, 0, 1.0);

    _animateCameraTo(focalDelta * current);
  }

  void _focusOnNormalizedPoint(Offset normalizedPoint, {double scale = 1.55}) {
    if (_lastMapViewportSize.isEmpty) return;
    final vw = _lastMapViewportSize.width;
    final vh = _lastMapViewportSize.height;
    final targetX = normalizedPoint.dx * vw;
    final targetY = normalizedPoint.dy * vh;

    final tx = (vw / 2) - targetX * scale;
    final ty = (vh * 0.42) - targetY * scale;

    final target = Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1.0)
      ..scaleByDouble(scale, scale, 1.0, 1.0);

    _animateCameraTo(target);
  }

  void _resetCameraOverview() {
    HapticFeedback.selectionClick();
    _animateCameraTo(Matrix4.identity());
  }

  void _toggleLiveAnimation() {
    HapticFeedback.selectionClick();
    setState(() {
      _isLiveAnimating = !_isLiveAnimating;
      if (_isLiveAnimating) {
        _movementController.repeat();
      } else {
        _movementController.stop();
      }
    });
  }

  Offset _liveCoordinatesFor(AdminMapVehiclePin pin, double progress) {
    if (pin.fleetStatus != FleetVehicleStatus.moving) {
      return Offset(pin.mapX, pin.mapY);
    }

    final waypoints = _movingRoutes[pin.code];
    if (waypoints == null || waypoints.length < 2) {
      final angle = progress * 2 * math.pi;
      return Offset(
        (pin.mapX + 0.04 * math.cos(angle)).clamp(0.14, 0.86),
        (pin.mapY + 0.03 * math.sin(angle)).clamp(0.22, 0.78),
      );
    }

    final segments = waypoints.length - 1;
    final scaled = (progress * segments) % segments;
    final index = scaled.floor();
    final localT = scaled - index;
    return Offset.lerp(waypoints[index], waypoints[index + 1], localT) ??
        Offset(pin.mapX, pin.mapY);
  }

  List<AdminMapVehiclePin> get _visiblePins {
    return _allPins.where((pin) {
      if (_selectedSector != AdminMapSector.all &&
          pin.sector != _selectedSector) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        return pin.code.toLowerCase().contains(q) ||
            pin.registrationNumber.toLowerCase().contains(q) ||
            pin.driverName.toLowerCase().contains(q) ||
            pin.locationRoad.toLowerCase().contains(q) ||
            pin.routeName.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  AdminMapVehiclePin? get _activePin {
    if (_selectedCode == null) return null;
    for (final p in _visiblePins) {
      if (p.code == _selectedCode) return p;
    }
    return null;
  }

  void _handleCallDriver(AdminMapVehiclePin pin) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Calling ${pin.driverName} (${pin.driverPhone})...',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF074221),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final pins = _visiblePins;
    final activePin = _activePin;

    return LayoutBuilder(
      builder: (context, rootConstraints) {
        final isWide = rootConstraints.maxWidth >= 720;
        final horizontalInset = isWide ? 24.0 : 16.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Top Header: Pin Logo + "Location" (+ role badge for Manager)
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalInset,
                10,
                horizontalInset,
                10,
              ),
              child: Row(
                children: [
                  const CecilGoLogoMark(width: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Location',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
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
            ),

            // 2. Floating White Search Pill (responsive width on web/tablet)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalInset),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 460 : double.infinity,
                  ),
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFFE3EEE7)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x100E3B20),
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
                          color: Color(0xFF425449),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.8,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF14211A),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search vehicle, route, or driver...',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 13.8,
                                fontWeight: FontWeight.w400,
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
              ),
            ),
            const SizedBox(height: 12),

            // 3. Full-height Scrollable/Zoomable Highland Map + Slide-up Telemetry Sheet
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 24 : 12,
                  0,
                  isWide ? 24 : 12,
                  92,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: LayoutBuilder(
                    builder: (context, mapConstraints) {
                      _lastMapViewportSize = Size(
                        mapConstraints.maxWidth,
                        mapConstraints.maxHeight,
                      );
                      return Stack(
                        children: [
                          // Scrollable, Pannable, Pinch/Wheel-Zoomable Map World
                          Positioned.fill(
                            child: InteractiveViewer(
                              transformationController: _mapTransformController,
                              minScale: 0.9,
                              maxScale: 3.0,
                              boundaryMargin: const EdgeInsets.all(140),
                              panEnabled: true,
                              scaleEnabled: true,
                              child: SizedBox(
                                width: mapConstraints.maxWidth,
                                height: mapConstraints.maxHeight,
                                child: Stack(
                                  children: [
                                    // Tapping empty map space dismisses the bottom badge card
                                    Positioned.fill(
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () {
                                          if (_selectedCode != null) {
                                            HapticFeedback.selectionClick();
                                            setState(() => _selectedCode = null);
                                          }
                                        },
                                        child: CustomPaint(
                                          painter: _HighlandEstateMapPainter(
                                            satelliteMode: _satelliteLayer,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Subtle Map Labels matching highland tea region
                                    Positioned(
                                      left: mapConstraints.maxWidth * 0.04,
                                      top: mapConstraints.maxHeight * 0.41,
                                      child: Transform.rotate(
                                        angle: 0.22,
                                        child: Text(
                                          'Gregory Lake Basin',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF477DA6),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: mapConstraints.maxWidth * 0.30,
                                      top: mapConstraints.maxHeight * 0.47,
                                      child: Text(
                                        'Single Tree Hill Reserve',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.2,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF4E7858),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: mapConstraints.maxWidth * 0.08,
                                      top: mapConstraints.maxHeight * 0.67,
                                      child: Transform.rotate(
                                        angle: -0.10,
                                        child: Text(
                                          'Pedro Tea Trail',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 8.8,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF6B8572),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: mapConstraints.maxWidth * 0.26,
                                      top: mapConstraints.maxHeight * 0.77,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: const Color(0xFFCBD5CE),
                                              ),
                                            ),
                                            child: Text(
                                              'A5',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w800,
                                                color: const Color(0xFF3E4B43),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'Gampola - Nuwara Eliya Hwy',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 9.0,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF5D6A62),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Interactive Vehicle Routes & Markers
                                    Positioned.fill(
                                      child: AnimatedBuilder(
                                        animation: _movementController,
                                        builder: (context, _) {
                                          final t = _movementController.value;
                                          return Stack(
                                            children: [
                                              Positioned.fill(
                                                child: IgnorePointer(
                                                  child: CustomPaint(
                                                    painter:
                                                        _ActiveVehicleRoutesPainter(
                                                      pins: pins,
                                                      routes: _movingRoutes,
                                                      routeColors: _routeColors,
                                                      progress: t,
                                                      selectedCode:
                                                          activePin?.code,
                                                      livePositionFor: (pin) =>
                                                          _liveCoordinatesFor(
                                                        pin,
                                                        t,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              for (final pin in pins)
                                                _buildVehicleMarker(
                                                  pin: pin,
                                                  liveOffset:
                                                      _liveCoordinatesFor(
                                                    pin,
                                                    t,
                                                  ),
                                                  pulseValue: t,
                                                  routeColor:
                                                      _routeColors[pin.code],
                                                  isSelected: pin.code ==
                                                      activePin?.code,
                                                  mapWidth:
                                                      mapConstraints.maxWidth,
                                                  mapHeight:
                                                      mapConstraints.maxHeight,
                                                ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                                // Top Filter Pills Row (All Active, Highland Sector, Factory Yard)
                                Positioned(
                                  left: 10,
                                  right: 10,
                                  top: 12,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        _SectorFilterPill(
                                          label:
                                              'All Active (${_allPins.length + 4})',
                                          selected: _selectedSector ==
                                              AdminMapSector.all,
                                          showLiveDot: true,
                                          onTap: () => setState(
                                            () => _selectedSector =
                                                AdminMapSector.all,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _SectorFilterPill(
                                          label: 'Highland Sector',
                                          icon: Icons.local_shipping_outlined,
                                          iconColor: const Color(0xFF9C6621),
                                          selected: _selectedSector ==
                                              AdminMapSector.highland,
                                          onTap: () => setState(
                                            () => _selectedSector =
                                                AdminMapSector.highland,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _SectorFilterPill(
                                          label: 'Factory Yard',
                                          icon: Icons.factory_outlined,
                                          iconColor: const Color(0xFF1A6B38),
                                          selected: _selectedSector ==
                                              AdminMapSector.factoryYard,
                                          onTap: () => setState(
                                            () => _selectedSector =
                                                AdminMapSector.factoryYard,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Weather & Elevation Pill (below filter pills)
                                Positioned(
                                  left: 10,
                                  top: 52,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.94,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x160E3B20),
                                          blurRadius: 8,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.cloud_outlined,
                                          size: 14,
                                          color: Color(0xFF1D6538),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          '1,860m • 19°C • ',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF2E3B33),
                                          ),
                                        ),
                                        Text(
                                          'Mist Clear',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF1E7E43),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Right-Side Map Control Buttons (Compass, Layers, Live Play/Pause, Zoom +/-, Recenter)
                                Positioned(
                                  right: 10,
                                  top: 52,
                                  child: Column(
                                    children: [
                                      _MapCircleControl(
                                        icon: Icons.explore_outlined,
                                        iconColor: const Color(0xFFC53B3B),
                                        tooltip: 'Reset Map View',
                                        onTap: () {
                                          setState(() {
                                            _selectedSector =
                                                AdminMapSector.all;
                                          });
                                          _resetCameraOverview();
                                        },
                                      ),
                                      const SizedBox(height: 8),
                                      _MapCircleControl(
                                        icon: Icons.layers_outlined,
                                        iconColor: _satelliteLayer
                                            ? const Color(0xFF0A4A25)
                                            : const Color(0xFF3A6AE0),
                                        tooltip: 'Toggle Satellite Layer',
                                        active: _satelliteLayer,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          setState(
                                            () => _satelliteLayer =
                                                !_satelliteLayer,
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 8),
                                      _MapCircleControl(
                                        icon: _isLiveAnimating
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        iconColor: _isLiveAnimating
                                            ? const Color(0xFF0A6B34)
                                            : const Color(0xFFB45309),
                                        tooltip: _isLiveAnimating
                                            ? 'Pause Live Tracking'
                                            : 'Resume Live Tracking',
                                        active: !_isLiveAnimating,
                                        onTap: _toggleLiveAnimation,
                                      ),
                                      const SizedBox(height: 8),
                                      // Google Map style Zoom In / Zoom Out pill
                                      Container(
                                        width: 36,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.96),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x1E0E3B20),
                                              blurRadius: 8,
                                              offset: Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Tooltip(
                                              message: 'Zoom In',
                                              child: InkWell(
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                  top: Radius.circular(18),
                                                ),
                                                onTap: () => _zoomBy(1.32),
                                                child: const SizedBox(
                                                  width: 36,
                                                  height: 34,
                                                  child: Icon(
                                                    Icons.add_rounded,
                                                    size: 19,
                                                    color: Color(0xFF1B3525),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const Divider(
                                              height: 1,
                                              thickness: 1,
                                              color: Color(0xFFE4ECE7),
                                            ),
                                            Tooltip(
                                              message: 'Zoom Out',
                                              child: InkWell(
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                  bottom: Radius.circular(18),
                                                ),
                                                onTap: () => _zoomBy(0.76),
                                                child: const SizedBox(
                                                  width: 36,
                                                  height: 34,
                                                  child: Icon(
                                                    Icons.remove_rounded,
                                                    size: 19,
                                                    color: Color(0xFF1B3525),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _MapCircleControl(
                                        icon: Icons.my_location_rounded,
                                        iconColor: const Color(0xFF3A6AE0),
                                        tooltip: 'Focus Active Vehicle',
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          final targetCode =
                                              _selectedCode ?? 'VC-401';
                                          setState(() {
                                            _selectedSector =
                                                AdminMapSector.all;
                                            _selectedCode = targetCode;
                                          });
                                          final targetPin = _allPins.firstWhere(
                                            (p) => p.code == targetCode,
                                            orElse: () => _allPins.first,
                                          );
                                          _focusOnNormalizedPoint(
                                            _liveCoordinatesFor(
                                              targetPin,
                                              _movementController.value,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),

                                // Subtle Map Attribution Badge
                                Positioned(
                                  left: 12,
                                  bottom: 18,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Google imagery ©2025',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9.2,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF5D6A62),
                                      ),
                                    ),
                                  ),
                                ),

                                // Slide-up Telemetry Card (responsive width on web/tablet)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: IgnorePointer(
                                    ignoring: activePin == null,
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth:
                                              isWide ? 440 : double.infinity,
                                        ),
                                        child: AnimatedSlide(
                                          duration:
                                              const Duration(milliseconds: 300),
                                          curve: Curves.easeOutCubic,
                                          offset: activePin != null
                                              ? Offset.zero
                                              : const Offset(0, 1.05),
                                          child: AnimatedOpacity(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            opacity:
                                                activePin != null ? 1.0 : 0.0,
                                            child: activePin == null
                                                ? const SizedBox.shrink()
                                                : _buildTelemetryBottomCard(
                                                    activePin,
                                                  ),
                                          ),
                                        ),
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
                ],
              );
      },
    );
  }

  Widget _buildTelemetryBottomCard(AdminMapVehiclePin activePin) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE5EFE8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1C0E3B20),
            blurRadius: 22,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Grabber handle (tap to dismiss) + close icon
            Row(
              children: [
                const SizedBox(width: 28),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedCode = null);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD0DBD4),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCode = null);
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF6B7D73),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

                        // Vehicle Plate Row + Distance Pill
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9F5EC),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.local_shipping_outlined,
                                color: Color(0xFF146633),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                activePin.registrationNumber,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF122319),
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7F5EA),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${activePin.distanceKm} km',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1C7A3D),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Row 1: DRIVER & IGNITION / GPS
                        Row(
                          children: [
                            Expanded(
                              child: _TelemetryInfoCard(
                                child: Row(
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor: activePin.avatarBg,
                                          child: Text(
                                            activePin.driverName[0],
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          right: -2,
                                          bottom: -2,
                                          child: Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF167C3D),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.check_rounded,
                                              size: 9,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'DRIVER',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 9.8,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF6B7B72),
                                              letterSpacing: 0.4,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            activePin.driverName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13.8,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF122319),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TelemetryInfoCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'IGNITION / GPS',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9.8,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF6B7B72),
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          activePin.ignitionOn ? 'ON' : 'OFF',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            color: activePin.ignitionOn
                                                ? const Color(0xFF17823F)
                                                : const Color(0xFF6B7B72),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.radio_button_checked_rounded,
                                          size: 16,
                                          color: activePin.ignitionOn
                                              ? const Color(0xFF21A04E)
                                              : const Color(0xFF8C9790),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Row 2: LOCATION & FUEL CONSUMPTION
                        Row(
                          children: [
                            Expanded(
                              child: _TelemetryInfoCard(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDDEEE1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.fork_right_rounded,
                                        size: 17,
                                        color: Color(0xFF1A5D34),
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'LOCATION',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 9.8,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF6B7B72),
                                              letterSpacing: 0.4,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            activePin.locationRoad,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13.2,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF122319),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TelemetryInfoCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'FUEL CONSUMPTION',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF6B7B72),
                                        letterSpacing: 0.35,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDDEEE1),
                                            borderRadius:
                                                BorderRadius.circular(7),
                                          ),
                                          child: const Icon(
                                            Icons.local_gas_station_outlined,
                                            size: 14,
                                            color: Color(0xFF1A5D34),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            activePin.fuelConsumptionLiters,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF122319),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Bottom Action Row: Circular Call Button + "View Details ->"
                        Row(
                          children: [
                            Tooltip(
                              message: 'Call Driver',
                              child: InkWell(
                                onTap: () => _handleCallDriver(activePin),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  width: 46,
                                  height: 46,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEAF4EC),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.call_outlined,
                                    color: Color(0xFF0E4722),
                                    size: 21,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    showVehicleDetailSheet(
                                      context,
                                      activePin.toFleetSummary(),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF074221),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'View Details',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
      ),
    );
  }

  Widget _buildVehicleMarker({
    required AdminMapVehiclePin pin,
    required Offset liveOffset,
    required double pulseValue,
    required Color? routeColor,
    required bool isSelected,
    required double mapWidth,
    required double mapHeight,
  }) {
    final isMoving = pin.fleetStatus == FleetVehicleStatus.moving;
    final activeColor = routeColor ?? const Color(0xFF1F9D55);
    final pulseWave = (math.sin(pulseValue * 8 * math.pi) + 1) / 2;
    final badgeWidth = isSelected ? 144.0 : 72.0;
    final left = (mapWidth * liveOffset.dx - (badgeWidth / 2))
        .clamp(6.0, math.max(6.0, mapWidth - badgeWidth - 6.0))
        .toDouble();
    final top = (mapHeight * liveOffset.dy - (isSelected ? 42.0 : 34.0))
        .clamp(82.0, math.max(82.0, mapHeight - 86.0))
        .toDouble();

    return Positioned(
      left: left,
      top: top,
      width: badgeWidth,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedCode = pin.code);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Code / Status Pill above the circular marker
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 10 : 9,
                vertical: isSelected ? 5 : 3.5,
              ),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0xFF0A4A25),
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x260E3B20),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: isSelected
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            pin.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0E2919),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD99B26),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            pin.statusLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF9C6D16),
                            ),
                          ),
                        ],
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isMoving) ...[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: activeColor,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 1),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            pin.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 4),

            // Circular marker with pulsing live ring for moving vehicles
            Stack(
              alignment: Alignment.center,
              children: [
                if (isMoving)
                  Container(
                    width: 40 + (pulseWave * 16),
                    height: 40 + (pulseWave * 16),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(
                        alpha: 0.30 * (1.0 - pulseWave * 0.65),
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                if (isSelected)
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4285F4).withValues(alpha: 0.24),
                      shape: BoxShape.circle,
                    ),
                  ),
                Container(
                  width: isSelected ? 40 : 34,
                  height: isSelected ? 40 : 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A4A25),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFE7C278)
                          : Colors.white,
                      width: 2.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3005331B),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    pin.markerIcon,
                    size: isSelected ? 19 : 16,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF0A4A25),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectorFilterPill extends StatelessWidget {
  const _SectorFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showLiveDot = false,
    this.icon,
    this.iconColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showLiveDot;
  final IconData? icon;
  final Color? iconColor;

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
          color: selected ? const Color(0xFF094A25) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? const Color(0xFF094A25)
                : const Color(0xFFDCE7DF),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x160E3B20),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLiveDot) ...[
              Container(
                width: 6.5,
                height: 6.5,
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF8FF59E)
                      : const Color(0xFF1A8E44),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ] else if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : iconColor,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF233229),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapCircleControl extends StatelessWidget {
  const _MapCircleControl({
    required this.icon,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? const Color(0xFFE5F4E9) : Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: const Color(0x280E3B20),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 19, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _TelemetryInfoCard extends StatelessWidget {
  const _TelemetryInfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4EC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

/// Highland Sri Lanka terrain, lake, green tea reserves, A5 golden highway,
/// and active blue-gold navigation route painter.
class _HighlandEstateMapPainter extends CustomPainter {
  const _HighlandEstateMapPainter({required this.satelliteMode});

  final bool satelliteMode;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Base terrain
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color =
            satelliteMode ? const Color(0xFFDDE9DF) : const Color(0xFFF3F6F2),
    );

    // Lush green estate reserve polygons
    final parkPaint = Paint()
      ..color = satelliteMode
          ? const Color(0xFFB7D8BF)
          : const Color(0xFFD9EDD8);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.24, h * 0.62),
        width: w * 0.44,
        height: h * 0.34,
      ),
      parkPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.84, h * 0.48),
        width: w * 0.42,
        height: h * 0.38,
      ),
      parkPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.56, h * 0.88),
        width: w * 0.44,
        height: h * 0.26,
      ),
      parkPaint,
    );

    // Gregory Lake Basin (left water body)
    final lakePath = Path()
      ..moveTo(0, h * 0.33)
      ..quadraticBezierTo(w * 0.16, h * 0.36, w * 0.13, h * 0.48)
      ..quadraticBezierTo(w * 0.08, h * 0.54, 0, h * 0.52)
      ..close();
    canvas.drawPath(lakePath, Paint()..color = const Color(0xFFB6D7EC));

    // White secondary roads
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(0, h * 0.29), Offset(w, h * 0.24), roadPaint);
    canvas.drawLine(Offset(0, h * 0.50), Offset(w, h * 0.49), roadPaint);
    canvas.drawLine(Offset(0, h * 0.72), Offset(w, h * 0.65), roadPaint);
    canvas.drawLine(Offset(w * 0.36, 0), Offset(w * 0.38, h), roadPaint);
    canvas.drawLine(Offset(w * 0.78, 0), Offset(w * 0.72, h), roadPaint);

    // Golden-amber A5 Highway corridor
    final highwayPath = Path()
      ..moveTo(w * 0.24, h)
      ..quadraticBezierTo(w * 0.48, h * 0.58, w * 0.84, h * 0.10);

    canvas.drawPath(
      highwayPath,
      Paint()
        ..color = const Color(0xFFF6D277)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );

    // Active blue completed route segment up to VC-401
    final completedRoute = Path()
      ..moveTo(w * 0.24, h)
      ..quadraticBezierTo(w * 0.38, h * 0.74, w * 0.54, h * 0.54);

    canvas.drawPath(
      completedRoute,
      Paint()
        ..color = const Color(0xFF2F7CF6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Dashed blue upcoming route segment from VC-401 toward VC-105
    final upcomingRoute = Path()
      ..moveTo(w * 0.54, h * 0.54)
      ..quadraticBezierTo(w * 0.66, h * 0.39, w * 0.75, h * 0.30);

    final dashPaint = Paint()
      ..color = const Color(0xFF2D6BB8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    for (final metric in upcomingRoute.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = math.min(dist + 5.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), dashPaint);
        dist += 11.0;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HighlandEstateMapPainter oldDelegate) {
    return oldDelegate.satelliteMode != satelliteMode;
  }
}

/// Draws each active vehicle's distinct travelling route, directional arrow,
/// and live active trail segment on the map.
class _ActiveVehicleRoutesPainter extends CustomPainter {
  const _ActiveVehicleRoutesPainter({
    required this.pins,
    required this.routes,
    required this.routeColors,
    required this.progress,
    required this.selectedCode,
    required this.livePositionFor,
  });

  final List<AdminMapVehiclePin> pins;
  final Map<String, List<Offset>> routes;
  final Map<String, Color> routeColors;
  final double progress;
  final String? selectedCode;
  final Offset Function(AdminMapVehiclePin pin) livePositionFor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    for (final pin in pins) {
      if (pin.fleetStatus != FleetVehicleStatus.moving) continue;
      final waypoints = routes[pin.code];
      if (waypoints == null || waypoints.length < 2) continue;

      final color = routeColors[pin.code] ?? const Color(0xFF0A7E3E);
      final isSelected = pin.code == selectedCode;
      final hasSelection = selectedCode != null;
      final baseAlpha = !hasSelection || isSelected ? 1.0 : 0.48;

      final fullPath = Path()
        ..moveTo(waypoints.first.dx * w, waypoints.first.dy * h);
      for (var i = 1; i < waypoints.length; i++) {
        fullPath.lineTo(waypoints[i].dx * w, waypoints[i].dy * h);
      }

      // Soft white route casing so each route stands out cleanly
      canvas.drawPath(
        fullPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.72 * baseAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 7.5 : 5.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      // Dashed full-route path in the vehicle's own route color
      final dashedPaint = Paint()
        ..color = color.withValues(alpha: 0.50 * baseAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 3.8 : 2.8
        ..strokeCap = StrokeCap.round;

      for (final metric in fullPath.computeMetrics()) {
        var dist = 0.0;
        while (dist < metric.length) {
          final next = math.min(dist + 7.0, metric.length);
          canvas.drawPath(metric.extractPath(dist, next), dashedPaint);
          dist += 13.0;
        }
      }

      // Waypoint stop markers along the route
      final dotFill = Paint()
        ..color = Colors.white.withValues(alpha: baseAlpha)
        ..style = PaintingStyle.fill;
      final dotStroke = Paint()
        ..color = color.withValues(alpha: 0.85 * baseAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      for (var i = 0; i < waypoints.length - 1; i++) {
        final pt = Offset(waypoints[i].dx * w, waypoints[i].dy * h);
        canvas.drawCircle(pt, isSelected ? 4.2 : 3.2, dotFill);
        canvas.drawCircle(pt, isSelected ? 4.2 : 3.2, dotStroke);
      }

      // Active solid trail from previous waypoint to current live position
      final segments = waypoints.length - 1;
      final scaled = (progress * segments) % segments;
      final segIndex = scaled.floor();
      final prevPt = Offset(
        waypoints[segIndex].dx * w,
        waypoints[segIndex].dy * h,
      );
      final liveNorm = livePositionFor(pin);
      final livePt = Offset(liveNorm.dx * w, liveNorm.dy * h);

      canvas.drawLine(
        prevPt,
        livePt,
        Paint()
          ..color = color.withValues(alpha: 0.95 * baseAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 4.5 : 3.4
          ..strokeCap = StrokeCap.round,
      );

      // Directional arrowhead ahead of the vehicle showing travel direction
      final nextPt = Offset(
        waypoints[segIndex + 1].dx * w,
        waypoints[segIndex + 1].dy * h,
      );
      final dir = nextPt - prevPt;
      if (dir.distance > 1.0) {
        final angle = math.atan2(dir.dy, dir.dx);
        final midPt = Offset.lerp(livePt, nextPt, 0.28) ?? livePt;
        const arrowLen = 7.0;
        const arrowSpread = 0.55;
        final arrowPath = Path()
          ..moveTo(midPt.dx, midPt.dy)
          ..lineTo(
            midPt.dx - arrowLen * math.cos(angle - arrowSpread),
            midPt.dy - arrowLen * math.sin(angle - arrowSpread),
          )
          ..moveTo(midPt.dx, midPt.dy)
          ..lineTo(
            midPt.dx - arrowLen * math.cos(angle + arrowSpread),
            midPt.dy - arrowLen * math.sin(angle + arrowSpread),
          );
        canvas.drawPath(
          arrowPath,
          Paint()
            ..color = color.withValues(alpha: 0.95 * baseAlpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ActiveVehicleRoutesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.selectedCode != selectedCode ||
        oldDelegate.pins != pins;
  }
}
