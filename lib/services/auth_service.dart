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
  factory AuthService() => _instance;
  AuthService._internal();
  
  // Token storage (in-memory for development)
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _tokenPayload;
  
  /// Save authentication tokens after successful login/register.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _tokenPayload = _decodeToken(accessToken);
  }
  
  /// Retrieve access token if valid.
  /// 
  /// Returns null if token is expired or not available.
  Future<String?> getAccessToken() async {
    if (_accessToken == null) {
      return null;
    }
    final expired = isTokenExpired();
    if (!expired) {
      return _accessToken;
    }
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
      return true;
    }
    
    final exp = _tokenPayload!['exp'] as int?;
    if (exp == null) {
      return true;
    }
    
    final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    final bufferTime = expiryDate.subtract(const Duration(seconds: 30));
    final isExpired = DateTime.now().isAfter(bufferTime);
    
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
      return null;
    }
  }
}
