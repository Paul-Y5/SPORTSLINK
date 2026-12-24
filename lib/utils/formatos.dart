import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String hora(DateTime d) => DateFormat('HH:mm').format(d);

/// "Hoje", "Amanhã" or a short date such as "Seg, 28 dez".
String dia(DateTime d, {DateTime? agora}) {
  final hoje = DateUtils.dateOnly(agora ?? DateTime.now());
  if (DateUtils.isSameDay(d, hoje)) return 'Hoje';
  if (DateUtils.isSameDay(d, DateUtils.addDaysToDate(hoje, 1))) return 'Amanhã';
  final semana = DateFormat.E('pt_PT').format(d).substring(0, 3);
  final mes = DateFormat.MMM('pt_PT').format(d).replaceAll('.', '');
  final ano = d.year == hoje.year ? '' : ' ${d.year}';
  return '${toBeginningOfSentenceCase(semana)}, ${d.day} $mes$ano';
}

String quando(DateTime d, {DateTime? agora}) => '${dia(d, agora: agora)}, ${hora(d)}';

String preco(double euros) => '${euros.toStringAsFixed(2).replaceAll('.', ',')} €';

String distancia(double km) {
  if (km < 0.95) return '${(km * 10).round() * 100} m';
  return '${km.toStringAsFixed(km < 10 ? 1 : 0).replaceAll('.', ',')} km';
}

String duracao(int minutos) {
  final horas = minutos ~/ 60, resto = minutos % 60;
  if (horas == 0) return '$resto min';
  return resto == 0 ? '$horas h' : '${horas}h${resto.toString().padLeft(2, '0')}';
}

String plural(int n, String um, String varios) => '$n ${n == 1 ? um : varios}';

/// Number typed with a comma or a dot.
double? numero(String texto) => double.tryParse(texto.trim().replaceAll(',', '.'));

/// Text without accents or capitals, to compare searches.
String semAcentos(String texto) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ', para = 'aaaaaeeeeiiiiooooouuuucn';
  return texto.toLowerCase().split('').map((c) {
    final i = de.indexOf(c);
    return i < 0 ? c : para[i];
  }).join();
}
