import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/campo_pub.dart';
import 'package:sports_link/utils/filter_campos.dart';

import '../fake_backend.dart';

void main() {
  test('each kind of field from the API survives the list filter', () {
    final campos = [
      Campo.fromJson(privateFieldJson()),
      Campo.fromJson({
        'id': 4,
        'nome': 'Polidesportivo',
        'tipo': 'publico',
        'ocupado': false,
        'ponto': {'id': 2, 'latitude': 40.6, 'longitude': -8.6},
        'entidade_responsavel': 'Câmara',
        'arrendador_id': null,
        'disponibilidades': [],
      }),
    ];

    final privados =
        filterCampos(campos: campos, query: '', isAscending: true, filtroTipo: 'privado');
    final publicos =
        filterCampos(campos: campos, query: '', isAscending: true, filtroTipo: 'publico');

    expect(privados.single, isA<CampoPriv>());
    expect((publicos.single as CampoPub).entidadePublicaResp, 'Câmara');
  });

  test('hours follow the API week, which starts on Sunday', () {
    final json = privateFieldJson()
      ..['disponibilidades'] = [
        {'dia_semana': 1, 'hora_abertura': '10:00', 'hora_fecho': '13:00', 'preco': 30.0},
        {'dia_semana': 2, 'hora_abertura': '09:00', 'hora_fecho': '22:00', 'preco': 20.0},
      ];
    final campo = Campo.fromJson(json) as CampoPriv;

    expect(campo.horariosDoDia(DateTime(2027, 1, 3)).single.abertura, '10:00'); // Sunday
    expect(campo.horariosDoDia(DateTime(2027, 1, 4)).single.fecho, '22:00'); // Monday
    expect(campo.horariosDoDia(DateTime(2027, 1, 5)), isEmpty); // Tuesday
    expect(campo.preco, 20.0); // lowest
    expect(campo.diasFuncionamento.keys, ['Domingo', 'Segunda-feira']);
  });
}
