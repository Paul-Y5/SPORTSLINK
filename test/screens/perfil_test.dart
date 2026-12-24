import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/screens/list_amigos_page.dart';
import 'package:sports_link/screens/login_page.dart';
import 'package:sports_link/screens/perfil_page.dart';

import '../ecra.dart';
import '../fake_backend.dart';

void main() {
  late FakeBackend backend;
  late Map<String, dynamic> me;

  setUp(() async {
    me = profileJson(xp: 50);
    backend =
        FakeBackend()
          ..routes['GET /api/users/me'] = ((_) => (200, me))
          ..routes['GET /api/amigos'] =
              ((_) => (
                200,
                [
                  {'id': 2, 'nome': 'Rui Costa', 'foto_url': null, 'nacionalidade': null},
                ],
              ))
          ..routes['GET /api/partidas'] =
              ((_) => (
                200,
                {
                  'partidas': [
                    matchJson(id: 1, start: DateTime(2026), players: [7, 2], estado: 'Finalizada'),
                    matchJson(id: 2, players: [7]),
                  ],
                  'total': 2,
                },
              ));
    await signIn();
  });

  testWidgets('counts only matches that were played', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      await tester.pumpWidget(ecra(const PerfilPage()));
      await settle(tester);

      expect(find.text('Ana Teste'), findsOneWidget);
      expect(find.bySemanticsLabel('1 partida jogada'), findsOneWidget);
      expect(find.bySemanticsLabel('1 amigo'), findsOneWidget);
      expect(find.text('Faltam 50 XP para o nível 2'), findsOneWidget);
    });
  });

  testWidgets('edits the profile and shows the change', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['PUT /api/users/me'] = (request) {
        me =
            profileJson()
              ..['descricao'] = jsonDecode(request.body)['descricao']
              ..['altura'] = 1.75;
        return (200, me);
      };
      await tester.pumpWidget(ecra(const PerfilPage()));
      await settle(tester);
      await tapVisible(tester, find.byTooltip('Editar perfil'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Sobre ti'), 'Jogo à baliza');
      await tester.enterText(find.widgetWithText(TextFormField, 'Altura (m)'), '1,75');
      await tapVisible(tester, find.text('Guardar'));

      final sent = jsonDecode(backend.sent('PUT', '/api/users/me').single.body);
      expect(sent['descricao'], 'Jogo à baliza');
      expect(sent, containsPair('peso', null), reason: 'an empty field is cleared');
      expect(sent['altura'], 1.75);
      expect(find.text('Jogo à baliza'), findsOneWidget);
    });
  });

  testWidgets('refuses an impossible height without calling the server', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      await tester.pumpWidget(ecra(const PerfilPage()));
      await settle(tester);
      await tapVisible(tester, find.byTooltip('Editar perfil'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Altura (m)'), '175');
      await tapVisible(tester, find.text('Guardar'));

      expect(find.textContaining('entre 1 e 2,5'), findsOneWidget);
      expect(backend.sent('PUT', '/api/users/me'), isEmpty);
    });
  });

  testWidgets('adds a friend by code and explains a refusal in the dialog', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['POST /api/amigos'] = (_) => (404, {'detail': 'Jogador não encontrado'});
      await tester.pumpWidget(ecra(const ListAmigosPage()));
      await settle(tester);
      expect(find.text('Rui Costa'), findsOneWidget);
      expect(find.textContaining('7'), findsWidgets, reason: 'my own code, to give to others');

      await tapVisible(tester, find.byTooltip('Adicionar amigo'));
      await tester.enterText(find.byType(TextField), '99');
      await tapVisible(tester, find.text('Adicionar'));

      expect(find.text('Jogador não encontrado'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });

  testWidgets('registration explains what is missing before calling the server', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      await tester.pumpWidget(ecra(const LoginPage()));
      await settle(tester);
      await tapVisible(tester, find.text('Registar'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'abc');
      await tapVisible(tester, find.text('Criar conta'));

      expect(find.text('Indica o teu nome'), findsOneWidget);
      expect(find.text('Indica a data de nascimento'), findsOneWidget);
      expect(find.textContaining('8 caracteres'), findsWidgets);
      expect(backend.requests, isEmpty);
    });
  });
}
