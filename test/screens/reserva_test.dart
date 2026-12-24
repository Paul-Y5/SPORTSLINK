import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/screens/minhas_reservas.dart';
import 'package:sports_link/screens/page_reserva.dart';
import 'package:sports_link/widgets/card_campo.dart';

import '../fake_backend.dart';

void main() {
  late FakeBackend backend;
  final amanha = DateTime.now().add(const Duration(days: 1));
  final amanhaIso = amanha.toIso8601String().split('T').first;
  final campo = Campo.fromJson(privateFieldJson()) as CampoPriv;

  setUpAll(() => initializeDateFormatting('pt_PT'));
  setUp(() async {
    backend = FakeBackend();
    backend.routes['GET /api/campos/3/ocupacao'] = (_) => (
          200,
          [
            {'data': amanhaIso, 'hora_inicio': '09:00', 'hora_fim': '10:00'}
          ]
        );
    backend.routes['GET /api/campos/3'] = (_) => (200, privateFieldJson());
    await signIn();
  });

  Widget app(Widget home) => ChangeNotifierProvider(
        create: (_) => UserProvider()..setUser(Jogador(id: 7, nome: 'Ana', email: 'ana@example.com')),
        child: MaterialApp(home: home),
      );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> chooseTomorrowAtTen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(PageReserva(campo: campo)));
    await settle(tester);
    if (amanha.month != DateTime.now().month) {
      await tapVisible(tester, find.byIcon(Icons.chevron_right));
    }
    // Already on screen; ensureVisible would drag the calendar to another month
    await tester.tap(find.byKey(ValueKey('dia-$amanhaIso')));
    await settle(tester);
    await tapVisible(tester, find.text('Escolher horário'));
    expect(find.text('09:00'), findsNothing, reason: 'already booked');
    await tapVisible(tester, find.text('10:00'));
    await tapVisible(tester, find.textContaining('10:00 – 12:00'));
  }

  testWidgets('sends the chosen slot to the server and asks for no card', (tester) async {
    await backend.run(() async {
      backend.routes['POST /api/reservas'] = (_) => (201, bookingJson());
      await chooseTomorrowAtTen(tester);
      expect(find.textContaining('40.00€'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tapVisible(tester, find.text('Confirmar Reserva'));

      final body = jsonDecode(backend.sent('POST', '/api/reservas').single.body);
      expect(body, {
        'campo_id': 3,
        'data': amanhaIso,
        'hora_inicio': '10:00',
        'hora_fim': '12:00',
      });
    });
  });

  testWidgets('says the slot was taken and loads the hours again', (tester) async {
    await backend.run(() async {
      backend.routes['POST /api/reservas'] = (_) => (409, {'detail': 'Horário já reservado'});
      await chooseTomorrowAtTen(tester);

      await tapVisible(tester, find.text('Confirmar Reserva'));

      expect(find.text('Horário já reservado'), findsOneWidget);
      expect(find.byType(PageReserva), findsOneWidget);
      expect(backend.sent('GET', '/api/campos/3/ocupacao'), hasLength(2));
    });
  });

  testWidgets('lists my bookings and cancels one after confirmation', (tester) async {
    await backend.run(() async {
      var estado = 'Pendente';
      backend.routes['GET /api/reservas'] = (_) => (200, [bookingJson(estado: estado)]);
      backend.routes['DELETE /api/reservas/11'] = (_) {
        estado = 'Cancelada';
        return (204, null);
      };
      await tester.pumpWidget(app(const MinhasReservasPage()));
      await settle(tester);
      expect(find.text('Pavilhão Ílhavo'), findsOneWidget);
      expect(find.textContaining('Pendente'), findsOneWidget);

      await tapVisible(tester, find.text('Cancelar reserva'));
      expect(backend.sent('DELETE', '/api/reservas/11'), isEmpty);
      await tapVisible(tester, find.text('Sim, cancelar'));

      expect(backend.sent('DELETE', '/api/reservas/11'), hasLength(1));
      expect(find.textContaining('Cancelada'), findsOneWidget);
      expect(find.text('Cancelar reserva'), findsNothing);
    });
  });

  testWidgets('shows a private field in the list', (tester) async {
    await tester.pumpWidget(app(Scaffold(body: CardCampo(campo: campo))));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('20.00€/h'), findsOneWidget);
  });
}
