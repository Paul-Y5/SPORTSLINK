/// Geographic position of a field.
class Ponto {
  final double latitude;
  final double longitude;

  const Ponto({required this.latitude, required this.longitude});

  factory Ponto.fromJson(Map<String, dynamic> json) => Ponto(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
  );
}
