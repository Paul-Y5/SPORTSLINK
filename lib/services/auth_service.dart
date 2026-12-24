import 'package:flutter/foundation.dart';
import 'dart:convert';

/// Service for managing JWT authentication tokens.
/// 
/// Handles token storage, validation, and expiration checking.
/// Uses singleton pattern to ensure consistent state across the app.
/// 
/// Note: For production, replace in-memory storage with flutter_secure_storage.
class AuthService {
  // Singleton instance
  static final AuthService _instance = AuthService._internal();
  factory AuthService() {
    debugPrint('AuthService: Factory called, returning instance with hashCode=${_instance.hashCode}');
    return _instance;
  }
  AuthService._internal() {
    debugPrint('AuthService._internal: Creating singleton instance with hashCode=$hashCode');
  }
  
  // Token storage (in-memory for development)
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _tokenPayload;
  
  /// Save authentication tokens after successful login/register.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    debugPrint('AuthService.saveTokens: [hashCode=$hashCode] Saving tokens...');
    debugPrint('AuthService.saveTokens: accessToken length=${accessToken.length}, starts with: ${accessToken.substring(0, 30)}...');
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _tokenPayload = _decodeToken(accessToken);
    debugPrint('AuthService.saveTokens: [hashCode=$hashCode] _accessToken is now: ${_accessToken != null ? "SET (len=${_accessToken!.length})" : "NULL"}');
    debugPrint('AuthService.saveTokens: _tokenPayload=$_tokenPayload');
    debugPrint('AuthService.saveTokens: Tokens saved successfully');
  }
  
  /// Retrieve access token if valid.
  /// 
  /// Returns null if token is expired or not available.
  Future<String?> getAccessToken() async {
    debugPrint('AuthService.getAccessToken: [hashCode=$hashCode] called');
    debugPrint('AuthService.getAccessToken: _accessToken=${_accessToken != null ? "present (len=${_accessToken!.length})" : "NULL"}');
    if (_accessToken == null) {
      debugPrint('AuthService.getAccessToken: RETURNING NULL - no token stored!');
      return null;
    }
    final expired = isTokenExpired();
    debugPrint('AuthService.getAccessToken: isTokenExpired=$expired');
    if (!expired) {
      debugPrint('AuthService.getAccessToken: RETURNING VALID TOKEN');
      return _accessToken;
    }
    debugPrint('AuthService.getAccessToken: RETURNING NULL - token expired!');
    return null;
  }
  
  /// Retrieve refresh token for token renewal.
  Future<String?> getRefreshToken() async {
    return _refreshToken;
  }
  
  /// Clear all stored tokens (logout).
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _tokenPayload = null;
    debugPrint('AuthService: Tokens cleared');
  }
  
  /// Check if user is authenticated with valid token.
  bool isAuthenticated() {
    return _accessToken != null && !isTokenExpired();
  }
  
  /// Check if current access token is expired.
  /// 
  /// Considers token expired 30 seconds before actual expiry
  /// to provide safety margin for API requests.
  bool isTokenExpired() {
    if (_tokenPayload == null) {
      debugPrint('AuthService: Token expired - payload is null');
      return true;
    }
    
    final exp = _tokenPayload!['exp'] as int?;
    if (exp == null) {
      debugPrint('AuthService: Token expired - exp claim is null. Payload: $_tokenPayload');
      return true;
    }
    
    final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    final bufferTime = expiryDate.subtract(const Duration(seconds: 30));
    final isExpired = DateTime.now().isAfter(bufferTime);
    
    debugPrint('AuthService: Token exp=$exp, expiryDate=$expiryDate, isExpired=$isExpired');
    return isExpired;
  }
  /// Extract user ID from current token.
  int? getUserId() {
    if (_tokenPayload == null) return null;
    final sub = _tokenPayload!['sub'];
    if (sub == null) return null;
    // JWT subject is now a string, convert to int
    if (sub is int) return sub;
    if (sub is String) return int.tryParse(sub);
    return null;
  }
  
  /// Decode JWT payload from token string.
  /// 
  /// Returns null if token format is invalid.
  Map<String, dynamic>? _decodeToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      return jsonDecode(decoded) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('AuthService: Failed to decode token: $e');
      return null;
    }
  }
}
