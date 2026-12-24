import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:latlong2/latlong.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/add_campo.dart';
import 'package:sports_link/screens/campo_details.dart';
import 'package:sports_link/screens/criar_partida.dart';
import 'package:sports_link/screens/editar_perfil.dart';
import 'package:sports_link/screens/jogador_page.dart';
import 'package:sports_link/screens/list_amigos_page.dart';
import 'package:sports_link/screens/list_campos.dart';
import 'package:sports_link/screens/login_page.dart';
import 'package:sports_link/screens/minhas_reservas.dart';
import 'package:sports_link/screens/page_reserva.dart';
import 'package:sports_link/screens/partida_page.dart';
import 'package:sports_link/screens/partidas_page.dart';
import 'package:sports_link/screens/perfil_page.dart';
import 'package:sports_link/screens/principal.dart';
import 'package:sports_link/screens/settings_help.dart';

import '../ecra.dart';
import '../fake_backend.dart';

/// Every screen on a small phone with the text at twice its size: the test fails if any part of
/// the layout overflows.
void main() {
  final match = matchJson(start: DateTime(2099, 6, 1, 18), players: [1, 7]);
  final screens = <String, Widget Function()>{
    'login': () => const LoginPage(),
    'home': () => const Principal(),
    'fields': () => const ListCampos(),
    'private field': () => CampoDetails(campo: Campo.fromJson(privateFieldJson())),
    'public field': () => CampoDetails(campo: Campo.fromJson(publicFieldJson())),
    'new field': () => const AddCampo(localInicial: LatLng(40.6, -8.6)),
    'booking': () => PageReserva(campo: CampoPriv.fromJson(privateFieldJson())),
    'bookings': () => const MinhasReservasPage(),
    'matches': () => const PartidasPage(),
    'match': () => PartidaPage(partida: Partida.fromJson(match)),
    'new match': () => CriarPartidaPage(campo: Campo.fromJson(publicFieldJson())),
    'profile': () => const PerfilPage(),
    'edit profile': () => const EditarPerfilPage(),
    'player': () => const JogadorPage(id: 1, nome: 'Rui Teste'),
    'friends': () => const ListAmigosPage(),
    'settings': () => const DefinicoesPage(),
  };

  setUpAll(() => initializeDateFormatting('pt_PT'));

  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name fits a small phone with large text', (tester) async {
      final backend =
          FakeBackend()
            ..routes['GET /api/users/me'] = ((_) => (200, profileJson()))
            ..routes['GET /api/users/1'] = ((_) => (200, profileJson(id: 1, nome: 'Rui Teste')))
            ..routes['GET /api/amigos'] =
                ((_) => (
                  200,
                  [
                    {'id': 1, 'nome': 'Rui Teste', 'foto_url': null, 'nacionalidade': 'Portugal'},
                  ],
                ))
            ..routes['GET /api/campos'] =
                ((_) => (
                  200,
                  {
                    'campos': [privateFieldJson(), publicFieldJson()],
                    'total': 2,
                  },
                ))
            ..routes['GET /api/campos/3'] = ((_) => (200, privateFieldJson()))
            ..routes['GET /api/campos/3/ocupacao'] = ((_) => (200, []))
            ..routes['GET /api/reservas'] = ((_) => (200, [bookingJson()]))
            ..routes['GET /api/partidas'] =
                ((_) => (
                  200,
                  {
                    'partidas': [match],
                    'total': 1,
                  },
                ))
            ..routes['GET /api/partidas/21'] = ((_) => (200, match));
      await signIn();
      await backend.run(() async {
        telemovel(tester, height: 640);
        tester.view.physicalSize = const Size(360, 640);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(ecra(build()));
        await settle(tester);
        expect(find.text('Tentar de novo'), findsNothing);

        // To the end, so that everything is laid out
        final list = find.byType(Scrollable).last;
        await tester.drag(list, const Offset(0, -2000), warnIfMissed: false);
        await settle(tester);
      });
    });
  }
}
