import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/campo_pub.dart';

import '../fake_backend.dart';

void main() {
  test('each kind of field from the API survives the list filter', () {
    final campos = [Campo.fromJson(privateFieldJson()), Campo.fromJson(publicFieldJson())];

    final privados = filtrarCampos(campos, tipo: TipoCampo.privado);
    final publicos = filtrarCampos(campos, tipo: TipoCampo.publico);

    expect(privados.single, isA<CampoPriv>());
    expect((publicos.single as CampoPub).entidadePublicaResp, 'Câmara');
  });

  test('with a location, the nearest field comes first', () {
    final longe = publicFieldJson(id: 1, nome: 'A')
      ..['ponto'] = {'latitude': 41.1, 'longitude': -8.6};
    final campos = [Campo.fromJson(longe), Campo.fromJson(publicFieldJson(id: 2, nome: 'B'))];

    expect(filtrarCampos(campos).map((c) => c.nome), ['A', 'B']);
    expect(filtrarCampos(campos, perto: const LatLng(40.6, -8.6)).map((c) => c.nome), ['B', 'A']);
  });

  test('hours follow the API week, which starts on Sunday', () {
    final json =
        privateFieldJson()
          ..['disponibilidades'] = [
            {'dia_semana': 1, 'hora_abertura': '10:00', 'hora_fecho': '13:00', 'preco': 30.0},
            {'dia_semana': 2, 'hora_abertura': '09:00', 'hora_fecho': '22:00', 'preco': 20.0},
          ];
    final campo = Campo.fromJson(json) as CampoPriv;

    expect(campo.horariosDoDia(DateTime(2027, 1, 3)).single.abertura, '10:00'); // Sunday
    expect(campo.horariosDoDia(DateTime(2027, 1, 4)).single.fecho, '22:00'); // Monday
    expect(campo.horariosDoDia(DateTime(2027, 1, 5)), isEmpty); // Tuesday
    expect(campo.preco, 20.0); // lowest
  });
}
