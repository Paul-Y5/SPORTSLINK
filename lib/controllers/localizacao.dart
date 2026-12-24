import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// The user's position, for distances, the map and the weather.
///
/// The permission is only requested by [pedir], when the user taps something that needs it.
class Localizacao with ChangeNotifier {
  LatLng? posicao;
  bool aObter = false;

  /// Uses the position if the user already allowed it.
  Future<void> carregar() async {
    try {
      final permissao = await Geolocator.checkPermission();
      if (_permitida(permissao)) await _ler();
    } catch (e) {
      debugPrint('Localização indisponível: $e');
    }
  }

  /// Asks for permission. Returns what to tell the user if there is no position.
  Future<String?> pedir() async {
    aObter = true;
    notifyListeners();
    try {
      final permissao = await Geolocator.requestPermission();
      if (_permitida(permissao)) {
        await _ler();
        return null;
      }
      return permissao == LocationPermission.deniedForever
          ? 'Autoriza a localização nas definições do telemóvel.'
          : 'Sem autorização para usar a localização.';
    } catch (_) {
      return 'Não foi possível obter a localização. Confirma se está ligada.';
    } finally {
      aObter = false;
      notifyListeners();
    }
  }

  static bool _permitida(LocationPermission p) =>
      p == LocationPermission.always || p == LocationPermission.whileInUse;

  Future<void> _ler() async {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)),
    );
    posicao = LatLng(p.latitude, p.longitude);
    notifyListeners();
  }
}
