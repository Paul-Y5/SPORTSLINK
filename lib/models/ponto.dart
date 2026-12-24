/// Geographic point model for field locations.
/// 
/// Compatible with backend API response format.
class Ponto {
  final int id;
  final double latitude;
  final double longitude;

  Ponto({
    required this.id,
    required this.latitude,
    required this.longitude,
  });

  /// Create default instance (for fallback)
  static Ponto defaultInstance() {
    return Ponto(
      id: 0,
      latitude: 0.0,
      longitude: 0.0,
    );
  }

  /// Create from backend JSON response
  factory Ponto.fromJson(Map<String, dynamic> json) {
    return Ponto(
      id: json['id'] as int? ?? 0,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  String toString() {
    return 'Ponto{id: $id, latitude: $latitude, longitude: $longitude}';
  }
}