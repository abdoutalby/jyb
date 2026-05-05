// modules/driver/navigation/in_app_navigation_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ─── Permission State Machine ────────────────────────────────────────────────

enum LocationPermissionStatus {
  checking,
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class InAppNavigationScreen extends StatefulWidget {
  final String destinationAddress;
  final String? destinationName;
  final double? destinationLat;
  final double? destinationLng;
  final double? startLat;
  final double? startLng;
  final bool useTestRoute;

  const InAppNavigationScreen({
    super.key,
    required this.destinationAddress,
    this.destinationName,
    this.destinationLat,
    this.destinationLng,
    this.startLat,
    this.startLng,
    this.useTestRoute = false,
  });

  @override
  State<InAppNavigationScreen> createState() => _InAppNavigationScreenState();
}

class _InAppNavigationScreenState extends State<InAppNavigationScreen>
    with WidgetsBindingObserver {
  // ── Map ──
  final MapController _mapController = MapController();
  bool _isMapReady = false;

  // ── Location ──
  LatLng? _currentLocation;
  LatLng? _destinationLocation;
  StreamSubscription<Position>? _locationSubscription;
  LocationPermissionStatus _permissionStatus = LocationPermissionStatus.checking;

  // ── Route ──
  List<LatLng> _routePoints = [];
  RouteInfo? _routeInfo;

  // ── UI State ──
  bool _isLoading = true;
  bool _isNavigating = false;
  String? _errorMessage;

  // ── Test fixtures ──
  static const Map<String, LatLng> _testLocations = {
    'Restaurant El Andalous': LatLng(36.9175, 10.0747),
    'Fast Food Al Andalus': LatLng(36.9168, 10.0752),
    'Pizzeria Napoli': LatLng(36.9190, 10.0741),
    'House 1 - Main Street': LatLng(36.9195, 10.0765),
    'House 2 - Residential Area': LatLng(36.9200, 10.0730),
    'House 3 - Near Mosque': LatLng(36.9185, 10.0770),
  };

  static final List<_TestRoutePair> _testRoutePairs = [
    _TestRoutePair('Restaurant El Andalous', 'House 1 - Main Street'),
    _TestRoutePair('Restaurant El Andalous', 'House 2 - Residential Area'),
    _TestRoutePair('Restaurant El Andalous', 'House 3 - Near Mosque'),
    _TestRoutePair('Fast Food Al Andalus', 'House 1 - Main Street'),
    _TestRoutePair('Pizzeria Napoli', 'House 1 - Main Street'),
  ];

  // ─────────────────────────────────────────────────────────────────────────
  // Lifecycle
  // ─────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _locationSubscription?.cancel();
    super.dispose();
  }

  /// Re-check permission when the user returns from Settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        (_permissionStatus == LocationPermissionStatus.denied ||
            _permissionStatus == LocationPermissionStatus.deniedForever ||
            _permissionStatus == LocationPermissionStatus.serviceDisabled)) {
      _initialize();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Permission helpers
  // ─────────────────────────────────────────────────────────────────────────

  Future<LocationPermissionStatus> _resolvePermissionStatus() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return LocationPermissionStatus.serviceDisabled;

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return switch (permission) {
      LocationPermission.always || LocationPermission.whileInUse =>
        LocationPermissionStatus.granted,
      LocationPermission.deniedForever =>
        LocationPermissionStatus.deniedForever,
      _ => LocationPermissionStatus.denied,
    };
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Initialisation
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _initialize() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (widget.useTestRoute) {
      // Test mode bypasses real permissions.
      setState(() => _permissionStatus = LocationPermissionStatus.granted);
      await _initializeTestRoute();
    } else {
      final status = await _resolvePermissionStatus();
      if (!mounted) return;

      setState(() => _permissionStatus = status);

      if (status == LocationPermissionStatus.granted) {
        await _initializeNavigation();
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _initializeTestRoute() async {
    _currentLocation = (widget.startLat != null && widget.startLng != null)
        ? LatLng(widget.startLat!, widget.startLng!)
        : _testLocations['Restaurant El Andalous'];

    _destinationLocation =
        (widget.destinationLat != null && widget.destinationLng != null)
            ? LatLng(widget.destinationLat!, widget.destinationLng!)
            : _testLocations['House 1 - Main Street'];

    await _fetchRoute();
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _initializeNavigation() async {
    await _fetchCurrentLocation();
    _resolveDestination();

    if (_currentLocation != null && _destinationLocation != null) {
      await _fetchRoute();
    }

    if (mounted) setState(() => _isLoading = false);

    _startLocationTracking();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Location
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _fetchCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 10));

      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
        });
      }
    } on TimeoutException {
      _setError('Could not determine your location (timeout). Please try again.');
    } catch (e) {
      _setError('Location error: ${e.toString()}');
    }
  }

  void _resolveDestination() {
    if (widget.destinationLat != null && widget.destinationLng != null) {
      _destinationLocation =
          LatLng(widget.destinationLat!, widget.destinationLng!);
    }
  }

  void _startLocationTracking() {
    _locationSubscription?.cancel();
    _locationSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen(
      (position) {
        if (mounted) {
          setState(() {
            _currentLocation = LatLng(position.latitude, position.longitude);
          });
        }
      },
      onError: (dynamic error) {
        // Stream errors (e.g. service toggled off mid-session) are non-fatal;
        // we keep the last known position and surface a snack-bar.
        _showSnackBar('Location tracking interrupted.');
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Routing
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _fetchRoute() async {
    if (_currentLocation == null || _destinationLocation == null) return;

    try {
      final uri = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${_currentLocation!.longitude},${_currentLocation!.latitude};'
        '${_destinationLocation!.longitude},${_destinationLocation!.latitude}'
        '?overview=full&geometries=geojson',
      );

      final response =
          await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final routes = data['routes'] as List<dynamic>?;

        if (routes != null && routes.isNotEmpty) {
          final route = routes[0] as Map<String, dynamic>;
          final coords =
              (route['geometry']['coordinates'] as List<dynamic>);

          final points = coords
              .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
              .toList();

          if (mounted) {
            setState(() {
              _routePoints = points;
              _routeInfo = RouteInfo(
                distance: (route['distance'] as num).toDouble() / 1000,
                duration: (route['duration'] as num).toDouble() / 60,
              );
              _errorMessage = null;
            });
          }

          if (_isMapReady) _fitMapToRoute();
          return;
        }
      }

      // OSRM returned an unexpected payload — fall back gracefully.
      _buildFallbackRoute();
    } on TimeoutException {
      _buildFallbackRoute();
      _showSnackBar('Route service timed out. Showing estimated route.');
    } catch (_) {
      _buildFallbackRoute();
    }
  }

  void _buildFallbackRoute() {
    if (_currentLocation == null || _destinationLocation == null) return;

    const steps = 20;
    final points = List.generate(steps + 1, (i) {
      final t = i / steps;
      return LatLng(
        _currentLocation!.latitude +
            (_destinationLocation!.latitude - _currentLocation!.latitude) * t,
        _currentLocation!.longitude +
            (_destinationLocation!.longitude - _currentLocation!.longitude) * t,
      );
    });

    double dist = 0;
    for (int i = 0; i < points.length - 1; i++) {
      dist += Geolocator.distanceBetween(
            points[i].latitude,
            points[i].longitude,
            points[i + 1].latitude,
            points[i + 1].longitude,
          ) /
          1000;
    }

    if (mounted) {
      setState(() {
        _routePoints = points;
        _routeInfo = RouteInfo(distance: dist, duration: dist * 2);
      });
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Map helpers
  // ─────────────────────────────────────────────────────────────────────────

  void _onMapReady() {
    _isMapReady = true;
    if (_routePoints.isNotEmpty) {
      _fitMapToRoute();
    } else if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 14);
    }
  }

  void _fitMapToRoute() {
    if (!_isMapReady || _routePoints.isEmpty) return;

    double minLat = _routePoints.first.latitude;
    double maxLat = minLat;
    double minLng = _routePoints.first.longitude;
    double maxLng = minLng;

    for (final p in _routePoints) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final center = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
    final maxDiff = [
      (maxLat - minLat).abs(),
      (maxLng - minLng).abs(),
    ].reduce((a, b) => a > b ? a : b);

    final zoom = switch (maxDiff) {
      < 0.01 => 15.0,
      < 0.05 => 13.0,
      < 0.1 => 12.0,
      < 0.5 => 11.0,
      _ => 10.0,
    };

    _mapController.move(center, zoom);
  }

  void _centerOnCurrentLocation() {
    if (_currentLocation != null && _isMapReady) {
      _mapController.move(_currentLocation!, 15);
    }
  }

  void _centerOnDestination() {
    if (_destinationLocation != null && _isMapReady) {
      _mapController.move(_destinationLocation!, 15);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Test-mode helpers
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _changeTestRoute(String restaurant, String house) async {
    setState(() {
      _currentLocation = _testLocations[restaurant];
      _destinationLocation = _testLocations[house];
      _isLoading = true;
    });
    await _fetchRoute();
    if (mounted) setState(() => _isLoading = false);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // UI helpers
  // ─────────────────────────────────────────────────────────────────────────

  void _setError(String msg) {
    if (mounted) setState(() => _errorMessage = msg);
  }

  void _showSnackBar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void _toggleNavigation() =>
      setState(() => _isNavigating = !_isNavigating);

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Show full-screen permission / error states before the map.
    if (_permissionStatus != LocationPermissionStatus.granted &&
        !widget.useTestRoute) {
      return _buildPermissionScreen();
    }

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorScreen(_errorMessage!);
    }

    return Scaffold(
      body: Stack(
        children: [
          _buildMap(),
          _buildTopBar(),
          _buildFloatingButtons(),
          _buildBottomSheet(),
        ],
      ),
    );
  }

  // ─── Permission screen ────────────────────────────────────────────────────

  Widget _buildPermissionScreen() {
    final (icon, title, body, primaryLabel, primaryAction, showSettings) =
        switch (_permissionStatus) {
      LocationPermissionStatus.serviceDisabled => (
          Iconsax.gps_slash,
          'Location Services Off',
          'Turn on Location Services in your device settings so this app can show your position and calculate routes.',
          'Open Settings',
          Geolocator.openLocationSettings,
          false,
        ),
      LocationPermissionStatus.deniedForever => (
          Iconsax.forbidden,
          'Permission Denied',
          'Location access was permanently denied. Open the app settings and grant "Location" permission to continue.',
          'Open App Settings',
          Geolocator.openAppSettings,
          false,
        ),
      _ => (
          Iconsax.location,
          'Location Required',
          'This screen needs your location to show your position on the map and calculate the route to the destination.',
          'Grant Permission',
          _initialize,
          false,
        ),
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                body,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey[600], height: 1.5),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async => await primaryAction(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(primaryLabel),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Go Back'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Error screen ─────────────────────────────────────────────────────────

  Widget _buildErrorScreen(String message) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(),
              const Icon(Iconsax.warning_2, size: 48, color: Colors.orange),
              const SizedBox(height: 24),
              Text(
                'Something went wrong',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(message,
                  style: TextStyle(color: Colors.grey[600]),
                  textAlign: TextAlign.center),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _initialize,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Retry'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Go Back'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Map ──────────────────────────────────────────────────────────────────

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLocation ?? const LatLng(36.9175, 10.0747),
        initialZoom: 14,
        onMapReady: _onMapReady,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.jyb_app',
        ),
        if (_routePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _routePoints,
                color: _isNavigating ? Colors.green : AppTheme.primaryColor,
                strokeWidth: 4,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (_currentLocation != null)
              _buildMarker(
                  _currentLocation!, Colors.blue, Iconsax.gps),
            if (_destinationLocation != null)
              _buildMarker(
                  _destinationLocation!, Colors.red, Iconsax.location),
          ],
        ),
      ],
    );
  }

  Marker _buildMarker(LatLng point, Color color, IconData icon) {
    return Marker(
      point: point,
      width: 40,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.3), blurRadius: 5),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  // ─── Top bar ──────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Iconsax.arrow_left, color: Colors.black),
                onPressed: () => Get.back(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
              ),
              const Spacer(),
              if (widget.useTestRoute)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'TEST MODE',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Floating buttons ─────────────────────────────────────────────────────

  Widget _buildFloatingButtons() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 60,
      right: 10,
      child: Column(
        children: [
          FloatingActionButton(
            heroTag: 'centerCurrent',
            mini: true,
            onPressed: _centerOnCurrentLocation,
            child: const Icon(Iconsax.gps),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'centerDest',
            mini: true,
            onPressed: _centerOnDestination,
            child: const Icon(Iconsax.location),
          ),
        ],
      ),
    );
  }

  // ─── Bottom sheet ─────────────────────────────────────────────────────────

  Widget _buildBottomSheet() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.4,
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 1.0,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Drag handle
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_routeInfo != null) _buildRouteInfoCard(),
                          const SizedBox(height: 16),
                          _buildDestinationRow(),
                          if (widget.useTestRoute) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 8),
                            const Text(
                              'Select Test Route',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            ..._testRoutePairs.map(
                              (r) => Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 8),
                                child: ElevatedButton(
                                  onPressed: () => _changeTestRoute(
                                      r.restaurant, r.house),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.orange.shade50,
                                    foregroundColor:
                                        Colors.orange.shade800,
                                    side: BorderSide(
                                        color: Colors.orange.shade300),
                                    minimumSize:
                                        const Size(double.infinity, 40),
                                  ),
                                  child: Text(
                                      '${r.restaurant} → ${r.house}'),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRouteInfoCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isNavigating
            ? Colors.green.shade50
            : AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            _isNavigating ? Iconsax.location : Iconsax.routing,
            color: _isNavigating ? Colors.green : AppTheme.primaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isNavigating ? 'Navigation Active' : 'Route Info',
                  style: TextStyle(
                    fontSize: 12,
                    color: _isNavigating
                        ? Colors.green
                        : AppTheme.primaryColor,
                  ),
                ),
                Text(
                  '${_routeInfo!.distanceText} • ${_routeInfo!.durationText}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _toggleNavigation,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  _isNavigating ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(_isNavigating ? 'Exit' : 'Start'),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationRow() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Iconsax.location, color: Colors.red),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.destinationName ?? 'Destination',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                widget.destinationAddress,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Models ───────────────────────────────────────────────────────────────────

class _TestRoutePair {
  final String restaurant;
  final String house;
  const _TestRoutePair(this.restaurant, this.house);
}

class RouteInfo {
  final double distance; // km
  final double duration; // minutes

  const RouteInfo({required this.distance, required this.duration});

  String get distanceText =>
      distance < 1 ? '${(distance * 1000).toInt()} m' : '${distance.toStringAsFixed(1)} km';

  String get durationText {
    if (duration < 60) return '${duration.toInt()} min';
    return '${(duration / 60).toInt()} h ${(duration % 60).toInt()} min';
  }
}