/// SPORTSLINK Location Service
///
/// Provides location features using free resources:
/// - GPS location (geolocator)
/// - Geocoding (Nominatim - free OpenStreetMap service)
/// - Routing (OSRM - free routing service)
/// - Distance calculations (Haversine formula)
/// - Nearby fields search
///
/// All services used are FREE and unlimited.

import 'dart:convert';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Location service for GPS, geocoding, and routing
class LocationService {
  /// Nominatim API for geocoding (free, OpenStreetMap)
  static const String _nominatimUrl = 'https://nominatim.openstreetmap.org';
  
  /// OSRM API for routing (free, open source)
  static const String _osrmUrl = 'https://router.project-osrm.org';
  
  /// User agent for Nominatim (required by their usage policy)
  static const String _userAgent = 'SPORTSLINK/1.0';
  
  /// Singleton instance
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();
  
  /// Current user position (cached)
  Position? _currentPosition;
  
  // ============================================================
  // GPS LOCATION
  // ============================================================
  
  /// Check and request location permissions
  Future<bool> checkPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }
  
  /// Get current GPS position
  Future<Position?> getCurrentPosition({bool forceRefresh = false}) async {
    if (_currentPosition != null && !forceRefresh) {
      return _currentPosition;
    }
    
    final hasPermission = await checkPermissions();
    if (!hasPermission) return null;
    
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      return _currentPosition;
    } catch (e) {
      return null;
    }
  }
  
  /// Stream position updates (for real-time tracking)
  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    );
  }
  
  // ============================================================
  // DISTANCE CALCULATIONS (Haversine Formula)
  // ============================================================
  
  /// Calculate distance between two points in kilometers
  /// Uses Haversine formula for accuracy
  double calculateDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const double earthRadius = 6371; // km
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }
  
  double _toRadians(double degrees) => degrees * (math.pi / 180);
  
  /// Calculate distance from current position to a point
  Future<double?> distanceToPoint(double lat, double lon) async {
    final position = await getCurrentPosition();
    if (position == null) return null;
    
    return calculateDistance(
      position.latitude, position.longitude,
      lat, lon,
    );
  }
  
  /// Format distance for display
  String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()} m';
    } else if (distanceKm < 10) {
      return '${distanceKm.toStringAsFixed(1)} km';
    } else {
      return '${distanceKm.round()} km';
    }
  }
  
  // ============================================================
  // NEARBY SEARCH
  // ============================================================
  
  /// Find fields within a radius (km) from current position
  /// Returns sorted list by distance
  Future<List<FieldWithDistance>> findNearbyFields(
    List<FieldLocation> fields,
    double radiusKm,
  ) async {
    final position = await getCurrentPosition();
    if (position == null) return [];
    
    final results = <FieldWithDistance>[];
    
    for (final field in fields) {
      final distance = calculateDistance(
        position.latitude, position.longitude,
        field.latitude, field.longitude,
      );
      
      if (distance <= radiusKm) {
        results.add(FieldWithDistance(
          field: field,
          distanceKm: distance,
        ));
      }
    }
    
    // Sort by distance (nearest first)
    results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    
    return results;
  }
  
  // ============================================================
  // GEOCODING (Nominatim - FREE)
  // ============================================================
  
  /// Search for an address and get coordinates
  /// Uses Nominatim (OpenStreetMap) - completely free
  Future<List<GeocodingResult>> searchAddress(String query) async {
    if (query.length < 3) return [];
    
    try {
      final response = await http.get(
        Uri.parse('$_nominatimUrl/search?q=${Uri.encodeComponent(query)}&format=json&limit=5'),
        headers: {'User-Agent': _userAgent},
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => GeocodingResult(
          displayName: item['display_name'],
          latitude: double.parse(item['lat']),
          longitude: double.parse(item['lon']),
          type: item['type'],
        )).toList();
      }
    } catch (e) {
      // Handle error silently
    }
    
    return [];
  }
  
  /// Get address from coordinates (reverse geocoding)
  Future<String?> getAddressFromCoordinates(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse('$_nominatimUrl/reverse?lat=$lat&lon=$lon&format=json'),
        headers: {'User-Agent': _userAgent},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['display_name'];
      }
    } catch (e) {
      // Handle error silently
    }
    
    return null;
  }
  
  // ============================================================
  // ROUTING (OSRM - FREE)
  // ============================================================
  
  /// Get route between two points
  /// Uses OSRM (Open Source Routing Machine) - free
  Future<RouteResult?> getRoute(
    double startLat, double startLon,
    double endLat, double endLon,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_osrmUrl/route/v1/driving/$startLon,$startLat;$endLon,$endLat'
          '?overview=full&geometries=geojson&steps=true'
        ),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['code'] == 'Ok' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final geometry = route['geometry']['coordinates'] as List;
          
          // Convert coordinates to LatLng list
          final points = geometry.map<LatLng>((coord) => 
            LatLng(coord[1].toDouble(), coord[0].toDouble())
          ).toList();
          
          // Extract turn-by-turn instructions
          final steps = <RouteStep>[];
          for (final leg in route['legs']) {
            for (final step in leg['steps']) {
              steps.add(RouteStep(
                instruction: step['maneuver']['type'],
                distance: step['distance'].toDouble(),
                duration: step['duration'].toDouble(),
                name: step['name'] ?? '',
              ));
            }
          }
          
          return RouteResult(
            distanceMeters: route['distance'].toDouble(),
            durationSeconds: route['duration'].toDouble(),
            polylinePoints: points,
            steps: steps,
          );
        }
      }
    } catch (e) {
      // Handle error silently
    }
    
    return null;
  }
  
  /// Get route from current position to destination
  Future<RouteResult?> getRouteToDestination(double destLat, double destLon) async {
    final position = await getCurrentPosition();
    if (position == null) return null;
    
    return getRoute(
      position.latitude, position.longitude,
      destLat, destLon,
    );
  }
  
  /// Format duration for display
  String formatDuration(double seconds) {
    final minutes = (seconds / 60).round();
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = minutes ~/ 60;
      final remainingMins = minutes % 60;
      return '$hours h $remainingMins min';
    }
  }
}

// ============================================================
// DATA CLASSES
// ============================================================

/// Field location data
class FieldLocation {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  
  FieldLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

/// Field with calculated distance
class FieldWithDistance {
  final FieldLocation field;
  final double distanceKm;
  
  FieldWithDistance({
    required this.field,
    required this.distanceKm,
  });
  
  String get formattedDistance => LocationService().formatDistance(distanceKm);
}

/// Geocoding search result
class GeocodingResult {
  final String displayName;
  final double latitude;
  final double longitude;
  final String? type;
  
  GeocodingResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.type,
  });
}

/// Route calculation result
class RouteResult {
  final double distanceMeters;
  final double durationSeconds;
  final List<LatLng> polylinePoints;
  final List<RouteStep> steps;
  
  RouteResult({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.polylinePoints,
    required this.steps,
  });
  
  String get formattedDistance => LocationService().formatDistance(distanceMeters / 1000);
  String get formattedDuration => LocationService().formatDuration(durationSeconds);
}

/// Single step in route directions
class RouteStep {
  final String instruction;
  final double distance;
  final double duration;
  final String name;
  
  RouteStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    required this.name,
  });
}
