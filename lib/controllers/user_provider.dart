import 'package:flutter/material.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/services/auth_service.dart';

/// The signed-in user.
class UserProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  final AuthService _auth = AuthService();

  Jogador? _user;
  bool _aTrabalhar = false;

  UserProvider() {
    _auth.sessoesTerminadas.addListener(_sessaoTerminou);
  }

  Jogador? get user => _user;
  bool get isLoading => _aTrabalhar;

  void _sessaoTerminou() {
    _user = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.sessoesTerminadas.removeListener(_sessaoTerminou);
    super.dispose();
  }

  /// Runs [acao], loads the profile and returns the message to show if something failed.
  Future<String?> _entrar(Future<void> Function() acao) async {
    _aTrabalhar = true;
    notifyListeners();
    String? erro;
    try {
      await acao();
      _user = Jogador.fromJson(await _api.getCurrentUser());
    } catch (e) {
      erro = mensagemDeErro(e);
    }
    _aTrabalhar = false;
    notifyListeners();
    return erro;
  }

  Future<String?> login(String email, String password) =>
      _entrar(() => _api.login(email: email, password: password));

  Future<String?> register({
    required String nome,
    required String email,
    required String password,
    required String dataNascimento,
    String? numTele,
  }) => _entrar(
    () => _api.register(
      nome: nome,
      email: email,
      password: password,
      dataNascimento: dataNascimento,
      numTele: numTele,
    ),
  );

  /// Continues the session saved on the device. Throws if the server cannot be reached.
  Future<void> continuarSessao() async {
    if (!await _auth.restaurar()) return;
    try {
      await atualizar();
    } on ApiException catch (e) {
      if (e.statusCode != 401) rethrow;
    }
  }

  /// Loads the profile again, for example after winning points.
  Future<void> atualizar() async => setUser(Jogador.fromJson(await _api.getCurrentUser()));

  Future<void> logout() => _api.logout();

  /// Deletes the account on the server. If it fails, the session stays.
  Future<void> deleteAccount() => _api.deleteAccount();

  Future<void> updateProfile({
    required String nome,
    required String numTele,
    required String nacionalidade,
    required String descricao,
    required double? peso,
    required double? altura,
  }) async {
    await _api.updateProfile(
      nome: nome,
      numTele: numTele,
      nacionalidade: nacionalidade,
      descricao: descricao,
      peso: peso,
      altura: altura,
    );
    await atualizar();
  }

  void setUser(Jogador? jogador) {
    _user = jogador;
    notifyListeners();
  }
}
