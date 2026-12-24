import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/criar_partida.dart';
import 'package:sports_link/screens/partida_page.dart';
import 'package:sports_link/screens/partidas_page.dart';

import '../ecra.dart';
import '../fake_backend.dart';

void main() {
  late FakeBackend backend;
  late List<Map<String, dynamic>> open, mine;

  setUp(() async {
    open = [
      matchJson(players: [1, 2], places: 4),
    ];
    mine = [];
    backend =
        FakeBackend()
          ..routes['GET /api/partidas'] =
              ((r) => (
                200,
                {'partidas': r.url.queryParameters['minhas'] == 'true' ? mine : open, 'total': 0},
              ));
    await signIn();
  });

  testWidgets('open matches say where, when and how many places are left', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      await tester.pumpWidget(ecra(const PartidasPage()));
      await settle(tester);

      expect(find.text('Polidesportivo'), findsOneWidget);
      expect(find.textContaining('18:00'), findsOneWidget);
      expect(find.textContaining('2 de 4'), findsOneWidget);
      expect(find.textContaining('2 lugares'), findsOneWidget);
    });
  });

  testWidgets('without open matches explains what to do next', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      open = [];
      await tester.pumpWidget(ecra(const PartidasPage()));
      await settle(tester);

      expect(find.textContaining('Ainda não há partidas'), findsOneWidget);
      expect(find.text('Criar partida'), findsWidgets);
    });
  });

  testWidgets('my matches tell apart the next ones from those already played', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      final ontem = DateTime.now().subtract(const Duration(days: 1));
      mine = [
        matchJson(id: 1, field: 'Jogado', start: ontem, players: [7, 1], estado: 'Finalizada'),
        matchJson(id: 2, field: 'Sozinho', start: ontem, players: [7]),
        matchJson(id: 3, field: 'Futuro', players: [7]),
      ];
      await tester.pumpWidget(ecra(const PartidasPage()));
      await settle(tester);
      await tapVisible(tester, find.text('As minhas'));

      expect(find.text('Terminada'), findsOneWidget);
      expect(find.text('Não se realizou'), findsOneWidget);
      final y = [
        for (final f in ['Futuro', 'Jogado']) tester.getTopLeft(find.text(f)).dy,
      ];
      expect(y.first, lessThan(y.last));
    });
  });

  testWidgets('joins and leaves a match', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['GET /api/partidas/21'] = (_) => (200, open.single);
      backend.routes['POST /api/partidas/21/join'] = (_) {
        open = [
          matchJson(players: [1, 2, 7], places: 4),
        ];
        return (200, open.single);
      };
      backend.routes['POST /api/partidas/21/leave'] = (_) => (204, null);
      await tester.pumpWidget(ecra(PartidaPage(partida: Partida.fromJson(open.single))));
      await settle(tester);

      await tapVisible(tester, find.text('Entrar na partida'));
      expect(find.text('Ana Teste (tu)'), findsOneWidget);
      expect(find.textContaining('3 de 4'), findsOneWidget);

      await tapVisible(tester, find.text('Sair da partida'));
      expect(backend.sent('POST', '/api/partidas/21/leave'), isEmpty, reason: 'asks first');
      await tapVisible(tester, find.text('Sair'));
      expect(backend.sent('POST', '/api/partidas/21/leave'), hasLength(1));
    });
  });

  testWidgets('a full match cannot be joined', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      final full = matchJson(players: [1, 2], places: 2);
      backend.routes['GET /api/partidas/21'] = (_) => (200, full);
      await tester.pumpWidget(ecra(PartidaPage(partida: Partida.fromJson(full))));
      await settle(tester);

      expect(find.text('Entrar na partida'), findsNothing);
      expect(find.text('Partida completa'), findsOneWidget);
    });
  });

  testWidgets('another player can be added as a friend from the match', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['GET /api/partidas/21'] = (_) => (200, open.single);
      backend.routes['GET /api/users/2'] = (_) => (200, profileJson(id: 2, nome: 'Jogador 2'));
      backend.routes['GET /api/amigos'] = (_) => (200, []);
      backend.routes['POST /api/amigos'] = (_) => (201, {'id': 2, 'nome': 'Jogador 2'});
      await tester.pumpWidget(ecra(PartidaPage(partida: Partida.fromJson(open.single))));
      await settle(tester);

      await tapVisible(tester, find.text('Jogador 2'));
      await tapVisible(tester, find.text('Adicionar amigo'));

      expect(jsonDecode(backend.sent('POST', '/api/amigos').single.body), {'jogador_id': 2});
    });
  });

  testWidgets('creates a match with the chosen day, time, duration and places', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['POST /api/partidas'] = (_) => (201, matchJson(players: [7]));
      final campo = Campo.fromJson(publicFieldJson());
      await tester.pumpWidget(
        ecra(CriarPartidaPage(campo: campo, inicioProposto: DateTime(2099, 6, 1, 18))),
      );
      await settle(tester);

      await tapVisible(tester, find.text('1h30'));
      await tapVisible(tester, find.byTooltip('Mais um lugar'));
      await tapVisible(tester, find.text('Criar partida').last);

      expect(jsonDecode(backend.sent('POST', '/api/partidas').single.body), {
        'campo_id': 4,
        'data_hora': '2099-06-01T18:00:00.000',
        'duracao': 90,
        'max_jogadores': 11,
      });
    });
  });

  testWidgets('keeps the form when the server refuses the match', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['POST /api/partidas'] =
          (_) => (409, {'detail': 'Já há uma partida neste campo a essa hora'});
      await tester.pumpWidget(
        ecra(
          CriarPartidaPage(
            campo: Campo.fromJson(publicFieldJson()),
            inicioProposto: DateTime(2099, 6, 1, 18),
          ),
        ),
      );
      await settle(tester);
      await tapVisible(tester, find.text('Criar partida').last);

      expect(find.textContaining('Já há uma partida'), findsOneWidget);
      expect(find.byType(CriarPartidaPage), findsOneWidget);
    });
  });
}
