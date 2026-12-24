import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/screens/add_campo.dart';
import 'package:sports_link/screens/campo_details.dart';
import 'package:sports_link/screens/list_campos.dart';

import '../ecra.dart';
import '../fake_backend.dart';

void main() {
  late FakeBackend backend;

  setUp(() async {
    final all = [
      privateFieldJson(),
      for (var i = 0; i < 59; i++) publicFieldJson(id: 100 + i, nome: 'Campo Público $i'),
    ];
    backend =
        FakeBackend()
          ..routes['GET /api/campos'] = ((r) {
            final page = int.parse(r.url.queryParameters['page']!);
            final size = int.parse(r.url.queryParameters['per_page']!);
            return (
              200,
              {'campos': all.skip((page - 1) * size).take(size).toList(), 'total': all.length},
            );
          })
          ..routes['GET /api/partidas'] = ((_) => (200, {'partidas': [], 'total': 0}));
    await signIn();
  });

  Future<void> openList(WidgetTester tester) async {
    telemovel(tester);
    await tester.pumpWidget(ecra(const ListCampos()));
    await settle(tester);
  }

  testWidgets('finds a field beyond the first page of results', (tester) async {
    await backend.run(() async {
      await openList(tester);
      await tester.enterText(find.byType(TextField), 'publico 58'); // without the accent
      await settle(tester);
      expect(find.text('Campo Público 58'), findsOneWidget);
      expect(find.text('Pavilhão Ílhavo'), findsNothing);
    });
  });

  testWidgets('shows only the fields that can be booked', (tester) async {
    await backend.run(() async {
      await openList(tester);
      await tapVisible(tester, find.text('Com reserva'));
      expect(find.text('Pavilhão Ílhavo'), findsOneWidget);
      expect(find.textContaining('Campo Público'), findsNothing);
    });
  });

  testWidgets('the whole card opens the field, without raw coordinates', (tester) async {
    await backend.run(() async {
      await openList(tester);
      expect(find.textContaining('40.6'), findsNothing);
      await tapVisible(tester, find.text('Com reserva'));
      await tapVisible(tester, find.text('Pavilhão Ílhavo'));
      expect(find.byType(CampoDetails), findsOneWidget);
    });
  });

  testWidgets('a failure can be retried instead of looking like an empty list', (tester) async {
    await backend.run(() async {
      final works = backend.routes['GET /api/campos']!;
      backend.routes['GET /api/campos'] = (_) => (500, null);
      await openList(tester);
      expect(find.textContaining('Nenhum campo'), findsNothing);

      backend.routes['GET /api/campos'] = works;
      await tapVisible(tester, find.text('Tentar de novo'));
      expect(find.text('Campo Público 0'), findsOneWidget);
    });
  });

  testWidgets('field page lists the week with the closed days', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      final json = privateFieldJson();
      (json['disponibilidades'] as List).removeAt(0); // Sunday
      await tester.pumpWidget(ecra(CampoDetails(campo: Campo.fromJson(json))));
      await settle(tester);

      expect(find.text('Segunda-feira'), findsOneWidget);
      expect(find.text('09:00 – 12:00'), findsNWidgets(6));
      expect(find.text('Fechado'), findsOneWidget);
      expect(find.text('Reservar'), findsOneWidget);
    });
  });

  testWidgets('a new field needs a name and a place on the map', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['POST /api/campos'] = (_) => (201, publicFieldJson());
      await tester.pumpWidget(ecra(const AddCampo()));
      await settle(tester);
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Adicionar campo'));

      expect(find.text('Indica o nome do campo'), findsOneWidget);
      expect(find.text('Marca o local no mapa'), findsOneWidget);
      expect(backend.sent('POST', '/api/campos'), isEmpty);

      await tester.enterText(find.widgetWithText(TextFormField, 'Nome'), 'Ringue');
      await settle(tester);
      expect(find.text('Indica o nome do campo'), findsNothing, reason: 'already corrected');
    });
  });

  testWidgets('sends the new field, accepting a comma in the measures', (tester) async {
    await backend.run(() async {
      telemovel(tester);
      backend.routes['POST /api/campos'] = (_) => (201, publicFieldJson());
      await tester.pumpWidget(ecra(const AddCampo(localInicial: LatLng(40.6, -8.6))));
      await settle(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Nome'), 'Campo da Vila');
      await tester.enterText(find.widgetWithText(TextFormField, 'Comprimento (m)'), '40,5');
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Adicionar campo'));

      expect(jsonDecode(backend.sent('POST', '/api/campos').single.body), {
        'nome': 'Campo da Vila',
        'latitude': 40.6,
        'longitude': -8.6,
        'tipo': 'publico',
        'comprimento': 40.5,
      });
    });
  });
}
