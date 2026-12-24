import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sports_link/main.dart';
import 'package:sports_link/screens/login_page.dart';
import 'package:sports_link/services/auth_service.dart';

import 'ecra.dart';
import 'fake_backend.dart';

void main() {
  late FakeBackend backend;

  setUp(() {
    AuthService().esquecerMemoria();
    FlutterSecureStorage.setMockInitialValues({});
    backend =
        FakeBackend()
          ..routes['POST /api/auth/refresh'] =
              ((_) => (
                200,
                {
                  'access_token': fakeToken(const Duration(minutes: 15)),
                  'refresh_token': 'refresh-2',
                },
              ))
          ..routes['GET /api/users/me'] = ((_) => (200, profileJson()))
          ..routes['GET /api/partidas'] = ((_) => (200, {'partidas': [], 'total': 0}))
          ..routes['GET /api/reservas'] = ((_) => (200, []))
          ..routes['GET /api/amigos'] = ((_) => (200, []))
          ..routes['GET /api/campos'] = ((_) => (200, {'campos': [], 'total': 0}));
  });

  Future<void> open(WidgetTester tester) async {
    telemovel(tester);
    await tester.pumpWidget(const Fornecedores(child: MyApp()));
    await settle(tester);
  }

  testWidgets('dates and times follow the Portuguese format', (tester) async {
    await backend.run(() => open(tester));

    final context = tester.element(find.byType(Scaffold).first);
    expect(const TimeOfDay(hour: 21, minute: 30).format(context), '21:30');
    expect(MaterialLocalizations.of(context).cancelButtonLabel.toLowerCase(), 'cancelar');
  });

  testWidgets('keeps the session after the app is closed', (tester) async {
    await backend.run(() async {
      await signIn();
      AuthService().esquecerMemoria(); // what closing the app does

      await open(tester);

      expect(find.textContaining('Olá, Ana'), findsOneWidget);
      expect(backend.sent('POST', '/api/auth/refresh'), hasLength(1));
    });
  });

  testWidgets('asks to log in when the saved session is no longer valid', (tester) async {
    await backend.run(() async {
      await signIn();
      AuthService().esquecerMemoria();
      backend.routes['POST /api/auth/refresh'] = (_) => (401, {'detail': 'Sessão inválida'});

      await open(tester);

      expect(find.byType(LoginPage), findsOneWidget);
    });
  });

  testWidgets('without network offers to try again instead of ending the session', (tester) async {
    await backend.run(() async {
      await signIn();
      AuthService().esquecerMemoria();
      var online = false;
      final refresh = backend.routes['POST /api/auth/refresh']!;
      backend.routes['POST /api/auth/refresh'] =
          (r) => online ? refresh(r) : throw http.ClientException('offline');

      await open(tester);
      expect(find.byType(LoginPage), findsNothing);
      expect(find.textContaining('Sem ligação'), findsOneWidget);

      online = true;
      await tapVisible(tester, find.text('Tentar de novo'));
      expect(find.textContaining('Olá, Ana'), findsOneWidget);
    });
  });

  testWidgets('goes back to the login when the server ends the session', (tester) async {
    await backend.run(() async {
      await signIn();
      await open(tester);
      expect(find.byType(LoginPage), findsNothing);

      await AuthService().saveTokens(
        accessToken: fakeToken(const Duration(minutes: -1)),
        refreshToken: 'revoked',
      );
      backend.routes['POST /api/auth/refresh'] = (_) => (401, {'detail': 'Sessão inválida'});
      await tester.tap(find.text('Reservas'));
      await settle(tester);

      expect(find.byType(LoginPage), findsOneWidget);
    });
  });

  testWidgets('system Back returns to the first tab before leaving the app', (tester) async {
    await backend.run(() async {
      await signIn();
      await open(tester);
      await tester.tap(find.text('Partidas'));
      await settle(tester);
      expect(find.text('Abertas'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settle(tester);

      expect(find.textContaining('Olá, Ana'), findsOneWidget);
    });
  });

  testWidgets('home shows whichever comes first, a booking or a match', (tester) async {
    await backend.run(() async {
      await signIn();
      backend.routes['GET /api/campos/3'] = (_) => (200, privateFieldJson());
      backend.routes['GET /api/reservas'] =
          (_) => (
            200,
            [bookingJson(id: 1, estado: 'Cancelada'), bookingJson(id: 2)..['data'] = '2098-05-01'],
          );
      backend.routes['GET /api/partidas'] =
          (r) => (
            200,
            {
              'partidas':
                  r.url.queryParameters['minhas'] == 'true'
                      ? [
                        matchJson(players: [7], start: DateTime(2099, 1, 1, 18)),
                      ]
                      : [],
              'total': 0,
            },
          );
      await open(tester);

      expect(find.text('Pavilhão Ílhavo'), findsOneWidget);
      expect(find.text('Polidesportivo'), findsNothing);
    });
  });
}
