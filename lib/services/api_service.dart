import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sports_link/config.dart';
import 'package:sports_link/services/auth_service.dart';

/// Exception thrown when API requests fail.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

/// Text to show the user for any failure of an API call.
String mensagemDeErro(Object erro) =>
    erro is ApiException ? erro.message : 'Sem ligação ao servidor. Tenta de novo.';

/// Central service for all API communications.
///
/// Provides methods for authentication, user management, field operations,
/// match handling, reservations, and friend management.
class ApiService {
  static const String baseUrl = '$apiBaseUrl/api';

  /// Changes after each write, so that open screens load their data again.
  static final ValueNotifier<int> alteracoes = ValueNotifier(0);

  /// Renewal in progress, shared by all requests that find the session expired.
  static Future<void>? _renewal;

  final AuthService _authService = AuthService();

  /// Build request headers with optional authentication.
  Future<Map<String, String>> _getHeaders({bool requireAuth = true}) async {
    final headers = {'Content-Type': 'application/json', 'Accept': 'application/json'};

    if (requireAuth) {
      if (await _authService.getAccessToken() == null &&
          await _authService.getRefreshToken() != null) {
        await (_renewal ??= refreshToken().whenComplete(() => _renewal = null));
      }
      final token = await _authService.getAccessToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// Process HTTP response and handle errors.
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }

    String message;
    try {
      final detail = jsonDecode(utf8.decode(response.bodyBytes))['detail'];
      // Validation errors come as a list
      message = detail is List ? 'Valor inválido em: ${detail.first['loc'].last}' : detail;
    } catch (_) {
      message = 'Erro no servidor (${response.statusCode})';
    }

    throw ApiException(message, statusCode: response.statusCode);
  }

  /// Same as [_handleResponse], for requests that change data shown in lists.
  dynamic _handleWrite(http.Response response) {
    final data = _handleResponse(response);
    alteracoes.value++;
    return data;
  }

  // ============================================================
  // AUTHENTICATION
  // ============================================================

  /// Register a new user account.
  ///
  /// Returns token data on success.
  /// Throws [ApiException] on validation errors or if email exists.
  Future<Map<String, dynamic>> register({
    required String nome,
    required String email,
    required String password,
    required String dataNascimento,
    String? numTele,
    String? nacionalidade,
    String? descricao,
    double? peso,
    double? altura,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: await _getHeaders(requireAuth: false),
      body: jsonEncode({
        'nome': nome,
        'email': email,
        'password': password,
        'data_nascimento': dataNascimento,
        if (numTele != null) 'num_tele': numTele,
        if (nacionalidade != null) 'nacionalidade': nacionalidade,
        if (descricao != null) 'descricao': descricao,
        if (peso != null) 'peso': peso,
        if (altura != null) 'altura': altura,
      }),
    );

    final data = _handleResponse(response);
    await _authService.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );
    return data;
  }

  /// Authenticate user with email and password.
  ///
  /// Returns token data on success.
  /// Throws [ApiException] on invalid credentials.
  Future<Map<String, dynamic>> login({required String email, required String password}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': email, 'password': password},
    );

    final data = _handleResponse(response);
    await _authService.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );
    return data;
  }

  /// Refresh access token using refresh token.
  Future<void> refreshToken() async {
    final refreshToken = await _authService.getRefreshToken();
    if (refreshToken == null) {
      throw ApiException('No refresh token available');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/auth/refresh'),
      headers: await _getHeaders(requireAuth: false),
      body: jsonEncode({'refresh_token': refreshToken}),
    );

    if (response.statusCode == 401) await _authService.clearTokens();
    final data = _handleResponse(response);
    await _authService.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );
  }

  /// Clear authentication tokens and log out.
  Future<void> logout() async {
    await _authService.clearTokens();
  }

  // ============================================================
  // USERS
  // ============================================================

  /// Get current authenticated user profile.
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await http.get(Uri.parse('$baseUrl/users/me'), headers: await _getHeaders());
    return _handleResponse(response);
  }

  /// Get user profile by ID.
  Future<Map<String, dynamic>> getUser(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/$userId'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response);
  }

  /// Update the current user's profile. Null clears a field.
  Future<Map<String, dynamic>> updateProfile({
    required String nome,
    required String? numTele,
    required String? nacionalidade,
    required String? descricao,
    required double? peso,
    required double? altura,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/me'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'nome': nome,
        'num_tele': numTele,
        'nacionalidade': nacionalidade,
        'descricao': descricao,
        'peso': peso,
        'altura': altura,
      }),
    );
    return _handleResponse(response);
  }

  /// Permanently delete the current user's account and end the session.
  Future<void> deleteAccount() async {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/me'),
      headers: await _getHeaders(),
    );
    _handleResponse(response);
    await logout();
  }

  /// All achievements, with the date for those the user has unlocked.
  Future<List<dynamic>> getConquistas() async {
    final response = await http.get(
      Uri.parse('$baseUrl/gamification/achievements'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response) as List<dynamic>;
  }

  // ============================================================
  // FIELDS
  // ============================================================

  /// List sports fields with optional filters and pagination.
  Future<Map<String, dynamic>> getCampos({String? tipo, int page = 1, int perPage = 10}) async {
    final queryParams = {
      'page': page.toString(),
      'per_page': perPage.toString(),
      if (tipo != null) 'tipo': tipo,
    };

    final uri = Uri.parse('$baseUrl/campos').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: await _getHeaders());
    return _handleResponse(response);
  }

  /// Get field details by ID.
  Future<Map<String, dynamic>> getCampo(int campoId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/campos/$campoId'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response);
  }

  /// Hours already booked in a private field, from [inicio] to [fim] (yyyy-MM-dd).
  Future<List<dynamic>> getOcupacao(int campoId, String inicio, String fim) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/campos/$campoId/ocupacao',
      ).replace(queryParameters: {'inicio': inicio, 'fim': fim}),
      headers: await _getHeaders(),
    );
    return _handleResponse(response) as List<dynamic>;
  }

  /// Create a new sports field.
  Future<Map<String, dynamic>> createCampo({
    required String nome,
    required double latitude,
    required double longitude,
    String tipo = 'publico',
    String? endereco,
    double? comprimento,
    double? largura,
    String? descricao,
    String? entidadeResponsavel,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/campos'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'nome': nome,
        'latitude': latitude,
        'longitude': longitude,
        'tipo': tipo,
        if (endereco != null) 'endereco': endereco,
        if (comprimento != null) 'comprimento': comprimento,
        if (largura != null) 'largura': largura,
        if (descricao != null) 'descricao': descricao,
        if (entidadeResponsavel != null) 'entidade_responsavel': entidadeResponsavel,
      }),
    );
    return _handleWrite(response);
  }

  // ============================================================
  // MATCHES
  // ============================================================

  /// List open matches, or the user's own, including past ones.
  Future<Map<String, dynamic>> getPartidas({bool minhas = false}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/partidas${minhas ? '?minhas=true' : ''}'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response);
  }

  /// Get match details by ID.
  Future<Map<String, dynamic>> getPartida(int partidaId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/partidas/$partidaId'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response);
  }

  /// Create a new match.
  Future<Map<String, dynamic>> createPartida({
    required int campoId,
    required String dataHora,
    int? duracao,
    int maxJogadores = 10,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/partidas'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'campo_id': campoId,
        'data_hora': dataHora,
        if (duracao != null) 'duracao': duracao,
        'max_jogadores': maxJogadores,
      }),
    );
    return _handleWrite(response);
  }

  /// Join an existing match.
  Future<Map<String, dynamic>> joinPartida(int partidaId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/partidas/$partidaId/join'),
      headers: await _getHeaders(),
    );
    return _handleWrite(response);
  }

  /// Leave a match.
  Future<void> leavePartida(int partidaId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/partidas/$partidaId/leave'),
      headers: await _getHeaders(),
    );
    _handleWrite(response);
  }

  // ============================================================
  // RESERVATIONS
  // ============================================================

  /// List current user's reservations.
  Future<List<dynamic>> getReservas() async {
    final response = await http.get(Uri.parse('$baseUrl/reservas'), headers: await _getHeaders());
    return _handleResponse(response) as List<dynamic>;
  }

  /// Create a field reservation.
  Future<Map<String, dynamic>> createReserva({
    required int campoId,
    required String data,
    required String horaInicio,
    required String horaFim,
    String? descricao,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reservas'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'campo_id': campoId,
        'data': data,
        'hora_inicio': horaInicio,
        'hora_fim': horaFim,
        if (descricao != null) 'descricao': descricao,
      }),
    );
    return _handleWrite(response);
  }

  /// Cancel a reservation.
  Future<void> cancelReserva(int reservaId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/reservas/$reservaId'),
      headers: await _getHeaders(),
    );
    _handleWrite(response);
  }

  // ============================================================
  // FRIENDS
  // ============================================================

  /// List current user's friends.
  Future<List<dynamic>> getAmigos() async {
    final response = await http.get(Uri.parse('$baseUrl/amigos'), headers: await _getHeaders());
    return _handleResponse(response) as List<dynamic>;
  }

  /// Add a friend by player ID.
  Future<Map<String, dynamic>> addAmigo(int jogadorId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/amigos'),
      headers: await _getHeaders(),
      body: jsonEncode({'jogador_id': jogadorId}),
    );
    return _handleWrite(response);
  }

  /// Remove a friend.
  Future<void> removeAmigo(int amigoId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/amigos/$amigoId'),
      headers: await _getHeaders(),
    );
    _handleWrite(response);
  }
}
