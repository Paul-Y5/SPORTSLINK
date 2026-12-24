import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the session tokens. The refresh token stays in the device's secure storage, so the
/// session survives closing the app; the access token lasts minutes and is only kept in memory.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const _chave = 'refresh_token';
  static const _cofre = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true, resetOnError: true),
  );

  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _tokenPayload;

  /// Changes each time a session ends, by the user or by the server.
  final ValueNotifier<int> sessoesTerminadas = ValueNotifier(0);

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _tokenPayload = _decodeToken(accessToken);
    try {
      await _cofre.write(key: _chave, value: refreshToken);
    } catch (e) {
      debugPrint('Sessão não guardada no dispositivo: $e');
    }
  }

  /// Loads the session left by a previous run. Returns whether there is one.
  Future<bool> restaurar() async {
    try {
      _refreshToken ??= await _cofre.read(key: _chave);
    } catch (e) {
      debugPrint('Sessão guardada ilegível: $e');
    }
    return _refreshToken != null;
  }

  /// Access token, or null when it is missing or expired.
  Future<String?> getAccessToken() async => isTokenExpired() ? null : _accessToken;

  Future<String?> getRefreshToken() async => _refreshToken;

  /// Ends the session (logout).
  Future<void> clearTokens() async {
    esquecerMemoria();
    try {
      await _cofre.delete(key: _chave);
    } catch (e) {
      debugPrint('Sessão não apagada do dispositivo: $e');
    }
    sessoesTerminadas.value++;
  }

  @visibleForTesting
  void esquecerMemoria() {
    _accessToken = null;
    _refreshToken = null;
    _tokenPayload = null;
  }

  /// Counts as expired 30 seconds early, to leave time for the request.
  bool isTokenExpired() {
    final exp = _tokenPayload?['exp'] as int?;
    if (exp == null) return true;
    final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    return DateTime.now().isAfter(expiry.subtract(const Duration(seconds: 30)));
  }

  Map<String, dynamic>? _decodeToken(String token) {
    try {
      final payload = base64Url.normalize(token.split('.')[1]);
      return jsonDecode(utf8.decode(base64Url.decode(payload))) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
