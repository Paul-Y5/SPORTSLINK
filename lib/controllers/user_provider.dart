import 'package:flutter/material.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/services/auth_service.dart';

/// Provider para gestão do estado do utilizador autenticado
class UserProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  
  Jogador? _user;
  bool _isLoading = false;
  String? _error;

  Jogador? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _authService.isAuthenticated() && _user != null;

  /// Login com email e password
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _apiService.login(email: email, password: password);
      await _loadCurrentUser();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = mensagemDeErro(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Registar novo utilizador
  Future<bool> register({
    required String nome,
    required String email,
    required String password,
    required String dataNascimento,
    String? numTele,
    String? nacionalidade,
    String? descricao,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _apiService.register(
        nome: nome,
        email: email,
        password: password,
        dataNascimento: dataNascimento,
        numTele: numTele,
        nacionalidade: nacionalidade,
        descricao: descricao,
      );
      await _loadCurrentUser();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = mensagemDeErro(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Logout
  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    notifyListeners();
  }
  
  /// Eliminar a conta no servidor. Em caso de erro, a sessão mantém-se.
  Future<void> deleteAccount() async {
    await _apiService.deleteAccount();
    _user = null;
    notifyListeners();
  }
  
  /// Carregar dados do utilizador atual
  Future<void> _loadCurrentUser() async {
    try {
      final data = await _apiService.getCurrentUser();
      _user = Jogador.fromJson(data);
    } catch (e) {
      debugPrint('Erro ao carregar utilizador: $e');
    }
  }
  
  /// Verificar autenticação ao iniciar app
  Future<void> checkAuth() async {
    if (_authService.isAuthenticated()) {
      await _loadCurrentUser();
      notifyListeners();
    }
  }
  
  /// Atualizar perfil
  Future<bool> updateProfile({
    String? nome,
    String? numTele,
    String? nacionalidade,
    String? descricao,
    double? peso,
    double? altura,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _apiService.updateProfile(
        nome: nome,
        numTele: numTele,
        nacionalidade: nacionalidade,
        descricao: descricao,
        peso: peso,
        altura: altura,
      );
      await _loadCurrentUser();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = mensagemDeErro(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Getters de conveniência
  String get userName => _user?.nome ?? 'Visitante';
  String get userEmail => _user?.email ?? '';
  int? get userId => _authService.getUserId();
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  /// Definir utilizador diretamente (for mock/testing)
  void setUser(Jogador? jogador) {
    _user = jogador;
    notifyListeners();
  }
}
