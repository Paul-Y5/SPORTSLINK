import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Current weather and whether it suits playing outdoors.
typedef Tempo = ({String descricao, IconData icone, bool bomParaJogar});

/// Weather from Open-Meteo, which needs no API key (free for non-commercial use).
class WeatherFetch {
  /// Null when the weather is not available: it is only a hint, not worth an error.
  Future<Tempo?> fetchWeather(double latitude, double longitude) async {
    // Two decimals (about 1 km) are enough for the weather and keep the exact place private
    final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toStringAsFixed(2),
      'longitude': longitude.toStringAsFixed(2),
      'current': 'temperature_2m,weather_code,wind_speed_10m',
      'wind_speed_unit': 'ms',
    });

    try {
      final response = await http.get(url);
      if (response.statusCode != 200) return null;
      final current = jsonDecode(response.body)['current'];
      final temp = (current['temperature_2m'] as num).toDouble();
      final wind = (current['wind_speed_10m'] as num).toDouble();
      final code = current['weather_code'] as int;
      final (texto, icone) = _descricao(code);
      return (
        descricao: '${temp.round()} °C, $texto',
        icone: icone,
        bomParaJogar: temp > 0 && temp < 30 && code <= 3 && wind < 10,
      );
    } catch (_) {
      return null;
    }
  }

  /// WMO weather codes, grouped.
  (String, IconData) _descricao(int code) => switch (code) {
    0 => ('céu limpo', Icons.wb_sunny_outlined),
    1 || 2 => ('pouco nublado', Icons.wb_cloudy_outlined),
    3 => ('nublado', Icons.cloud_outlined),
    45 || 48 => ('nevoeiro', Icons.foggy),
    >= 71 && <= 77 || 85 || 86 => ('neve', Icons.ac_unit),
    >= 95 => ('trovoada', Icons.thunderstorm_outlined),
    _ => ('chuva', Icons.water_drop_outlined),
  };
}
