import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sports_link/services/auth_service.dart';

/// Stands in for the backend: routes are "METHOD /path" and every request is kept.
class FakeBackend {
  final Map<String, (int, Object?) Function(http.Request)> routes = {};
  final List<http.Request> requests = [];

  late final http.Client client = MockClient((request) async {
    requests.add(request);
    final route = routes['${request.method} ${request.url.path}'];
    if (route == null) return http.Response('{"detail": "no route"}', 404);
    final (status, body) = route(request);
    return http.Response.bytes(
      body == null ? const [] : utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json'},
    );
  });

  Iterable<http.Request> sent(String method, String path) =>
      requests.where((r) => r.method == method && r.url.path == path);

  Future<T> run<T>(Future<T> Function() body) => http.runWithClient(body, () => client);
}

String fakeToken(Duration validFor, {String id = '7'}) {
  String part(Object json) => base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final expiry = DateTime.now().add(validFor).millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256'})}.${part({'sub': id, 'exp': expiry})}.signature';
}

/// Starts with empty device storage and the given session.
Future<void> signIn({Duration validFor = const Duration(minutes: 15)}) {
  FlutterSecureStorage.setMockInitialValues({});
  return AuthService().saveTokens(accessToken: fakeToken(validFor), refreshToken: 'refresh-1');
}

Map<String, dynamic> profileJson({int id = 7, String nome = 'Ana Teste', int xp = 0}) => {
  'id': id,
  'utilizador': {'id': id, 'nome': nome, 'email': 'ana@example.com', 'nacionalidade': null},
  'data_nascimento': '2000-01-01',
  'descricao': null,
  'peso': null,
  'altura': null,
  'xp': xp,
  'level': 1,
  'conquistas': [],
};

Map<String, dynamic> publicFieldJson({int id = 4, String nome = 'Polidesportivo'}) => {
  'id': id,
  'nome': nome,
  'tipo': 'publico',
  'ponto': {'id': 2, 'latitude': 40.6, 'longitude': -8.6},
  'entidade_responsavel': 'Câmara',
  'arrendador_id': null,
  'disponibilidades': [],
};

/// Match with [players] places taken, starting at [start]. Player 7 is the signed-in user.
Map<String, dynamic> matchJson({
  int id = 21,
  String field = 'Polidesportivo',
  DateTime? start,
  List<int> players = const [1],
  int places = 10,
  String estado = 'Aguardando',
}) => {
  'id': id,
  'campo_id': 4,
  'campo': {
    'id': 4,
    'nome': field,
    'endereco': null,
    'ponto': {'id': 2, 'latitude': 40.6, 'longitude': -8.6},
  },
  'data_hora': (start ?? DateTime(2099, 6, 1, 18)).toIso8601String(),
  'duracao': 60,
  'max_jogadores': places,
  'no_jogadores': players.length,
  'jogadores': [
    for (final p in players) {'id': p, 'nome': p == 7 ? 'Ana Teste' : 'Jogador $p', 'level': 1},
  ],
  'estado': estado,
  'resultado': null,
};

/// Field open 09:00-12:00 every day, 20 per hour.
Map<String, dynamic> privateFieldJson({int id = 3}) => {
  'id': id,
  'nome': 'Pavilhão Ílhavo',
  'tipo': 'privado',
  'ocupado': false,
  'ponto': {'id': 1, 'latitude': 40.6, 'longitude': -8.6},
  'arrendador_id': 1,
  'disponibilidades': [
    for (var day = 1; day <= 7; day++)
      {'dia_semana': day, 'hora_abertura': '09:00', 'hora_fecho': '12:00', 'preco': 20.0},
  ],
};

Map<String, dynamic> bookingJson({int id = 11, String estado = 'Pendente'}) => {
  'id': id,
  'campo_id': 3,
  'jogador_id': 7,
  'data': '2099-06-01',
  'hora_inicio': '10:00',
  'hora_fim': '11:00',
  'total_pagamento': 20.0,
  'estado': estado,
  'created_at': '2026-12-24T10:00:00',
};
