import 'package:flutter_test/flutter_test.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/utils/horarios.dart';

void main() {
  const manha = Disponibilidade(diaSemana: 2, abertura: '09:00', fecho: '13:00', preco: 20);
  const tarde = Disponibilidade(diaSemana: 2, abertura: '15:00', fecho: '17:00', preco: 25);

  List<String> inicios(List<VagaInicio> vagas) => [for (final v in vagas) v.inicio];

  test('offers every full hour while open', () {
    expect(inicios(vagasDoDia([manha, tarde], [])), [
      '09:00',
      '10:00',
      '11:00',
      '12:00',
      '15:00',
      '16:00',
    ]);
  });

  test('skips hours touched by a booking, even in part', () {
    expect(inicios(vagasDoDia([manha], [('10:30', '11:30')])), ['09:00', '12:00']);
  });

  test('longest booking stops at the next booking or at closing time', () {
    final vagas = vagasDoDia([manha, tarde], [('12:00', '13:00')]);
    expect(vagas.first.maxHoras, 3);
    expect(vagas.last.maxHoras, 1);
  });

  test('hours that already passed today are not offered', () {
    expect(inicios(vagasDoDia([manha], [], depoisDe: '10:15')), ['11:00', '12:00']);
  });

  test('end time and price come from the chosen slot', () {
    final vaga = vagasDoDia([tarde], []).first;
    expect(vaga.fim(2), '17:00');
    expect(vaga.precoPorHora, 25);
  });
}
