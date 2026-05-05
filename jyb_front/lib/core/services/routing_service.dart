// services/routing_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  // Using OSRM (Open Source Routing Machine) - Free and open source
  static const String osrmUrl = 'https://router.project-osrm.org/route/v1/driving/';

  // Alternative: Use OSRM demo server (free, rate limited)
  // For production, consider self-hosting or using a free tier of a mapping service

  static Future<List<LatLng>> getRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) async {
    try {
      final url = '$osrmUrl/$startLng,$startLat;$endLng,$endLat?overview=full&geometries=geojson';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final coordinates = data['routes'][0]['geometry']['coordinates'] as List;
          return coordinates.map((coord) => LatLng(coord[1], coord[0])).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error getting route: $e');
      return [];
    }
  }

  static Future<RouteInfo?> getRouteInfo({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) async {
    try {
      final url = '$osrmUrl/$startLng,$startLat;$endLng,$endLat?overview=full&geometries=geojson';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final distance = route['distance'] / 1000; // Convert to km
          final duration = route['duration'] / 60; // Convert to minutes

          return RouteInfo(
            distance: distance,
            duration: duration,
            distanceText: _formatDistance(distance),
            durationText: _formatDuration(duration),
          );
        }
      }
      return null;
    } catch (e) {
      print('Error getting route info: $e');
      return null;
    }
  }

  static String _formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).toInt()} m';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  static String _formatDuration(double minutes) {
    if (minutes < 60) {
      return '${minutes.toInt()} min';
    }
    final hours = (minutes / 60).toInt();
    final mins = (minutes % 60).toInt();
    return '$hours hr $mins min';
  }
}

class RouteInfo {
  final double distance;
  final double duration;
  final String distanceText;
  final String durationText;

  RouteInfo({
    required this.distance,
    required this.duration,
    required this.distanceText,
    required this.durationText,
  });
}