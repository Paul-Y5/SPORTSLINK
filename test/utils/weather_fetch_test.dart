import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/utils/weather_fetch.dart';

import '../fake_backend.dart';

void main() {
  (int, Object) weather(int code, double temperature, double wind) => (
    200,
    {
      'current': {'temperature_2m': temperature, 'weather_code': code, 'wind_speed_10m': wind},
    },
  );

  test('describes the weather and says whether to play outside', () async {
    final backend = FakeBackend()..routes['GET /v1/forecast'] = (_) => weather(0, 15.4, 3);
    final result = await backend.run(() => WeatherFetch().fetchWeather(40.6, -8.6));
    expect(result!.descricao, '15 °C, céu limpo');
    expect(result.bomParaJogar, isTrue);
  });

  test('rain or strong wind suggests playing indoors', () async {
    for (final reply in [weather(61, 15, 3), weather(0, 15, 14)]) {
      final backend = FakeBackend()..routes['GET /v1/forecast'] = (_) => reply;
      final result = await backend.run(() => WeatherFetch().fetchWeather(40.6, -8.6));
      expect(result!.bomParaJogar, isFalse);
    }
  });

  test('says nothing when the weather service fails', () async {
    final backend = FakeBackend()..routes['GET /v1/forecast'] = (_) => (500, null);
    expect(await backend.run(() => WeatherFetch().fetchWeather(40.6, -8.6)), isNull);
  });
}
