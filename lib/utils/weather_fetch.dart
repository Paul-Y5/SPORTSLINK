import 'dart:convert';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// Current weather from Open-Meteo, which needs no API key (free for non-commercial use).
class WeatherFetch {
  Future<String> getCityFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      return placemarks.first.locality ?? 'Localização atual';
    } catch (_) {
      return 'Localização atual';
    }
  }

  Future<Map<String, String>> fetchWeather(double latitude, double longitude) async {
    // Two decimals (about 1 km) are enough for the weather and keep the exact place private
    final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toStringAsFixed(2),
      'longitude': longitude.toStringAsFixed(2),
      'current': 'temperature_2m,weather_code,wind_speed_10m',
      'wind_speed_unit': 'ms',
    });

    try {
      final response = await http.get(url);
      if (response.statusCode != 200) {
        return {'weatherStatus': 'Erro ao carregar tempo', 'weatherFeedback': ''};
      }
      final current = jsonDecode(response.body)['current'];
      final temp = (current['temperature_2m'] as num).toDouble();
      final wind = (current['wind_speed_10m'] as num).toDouble();
      final code = current['weather_code'] as int;

      final bom = temp > 0 && temp < 30 && code <= 3 && wind < 10;
      return {
        'weatherStatus': '${temp.toStringAsFixed(0)}°C, ${_descricao(code)}',
        'weatherFeedback': bom
            ? '✅ Está ótimo para jogar ao ar livre!'
            : '⚠️ Hoje talvez seja melhor jogar num local coberto.',
      };
    } catch (_) {
      return {'weatherStatus': 'Erro de conexão', 'weatherFeedback': ''};
    }
  }

  /// WMO weather codes, grouped.
  String _descricao(int code) => switch (code) {
        0 => 'Céu limpo',
        1 || 2 => 'Pouco nublado',
        3 => 'Nublado',
        45 || 48 => 'Nevoeiro',
        >= 71 && <= 77 || 85 || 86 => 'Neve',
        >= 95 => 'Trovoada',
        _ => 'Chuva',
      };

  Future<Map<String, String>> getLocationAndFetchWeather() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return {
          'weatherStatus': 'Permissão de localização negada.',
          'weatherFeedback': '⚠️ Não foi possível obter a localização.',
        };
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );
      return {
        ...await fetchWeather(position.latitude, position.longitude),
        'city': await getCityFromCoordinates(position.latitude, position.longitude),
      };
    } catch (_) {
      return {
        'weatherStatus': 'Erro ao obter localização.',
        'weatherFeedback': '⚠️ Não foi possível determinar o clima.',
      };
    }
  }
}
