import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sports_link/utils/formatos.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_PT'));
  final agora = DateTime(2026, 12, 24, 16);

  test('near days are named, others show the date', () {
    expect(quando(DateTime(2026, 12, 24, 18), agora: agora), 'Hoje, 18:00');
    expect(quando(DateTime(2026, 12, 25, 9, 30), agora: agora), 'Amanhã, 09:30');
    expect(quando(DateTime(2026, 12, 28, 18), agora: agora), 'Seg, 28 dez, 18:00');
    expect(quando(DateTime(2027, 1, 4, 18), agora: agora), 'Seg, 4 jan 2027, 18:00');
  });

  test('prices and distances use the Portuguese format', () {
    expect(preco(42.5), '42,50 €');
    expect(distancia(0.42), '400 m');
    expect(distancia(3.26), '3,3 km');
    expect(distancia(41.7), '42 km');
  });
}
