import 'package:sports_link/models/campo.dart';

/// Opening hours and hourly price for one day of the week.
class Disponibilidade {
  final int diaSemana; // 1 is Sunday, 7 is Saturday
  final String abertura; // HH:MM
  final String fecho;
  final double preco;

  const Disponibilidade({
    required this.diaSemana,
    required this.abertura,
    required this.fecho,
    required this.preco,
  });

  factory Disponibilidade.fromJson(Map<String, dynamic> json) => Disponibilidade(
    diaSemana: json['dia_semana'] as int,
    abertura: json['hora_abertura'] as String,
    fecho: json['hora_fecho'] as String,
    preco: (json['preco'] as num).toDouble(),
  );
}

class CampoPriv extends Campo {
  final List<Disponibilidade> disponibilidades;

  CampoPriv.fromJson(super.json)
    : disponibilidades = [
        for (final item in json['disponibilidades'] ?? []) Disponibilidade.fromJson(item),
      ],
      super.deJson();

  /// Lowest hourly price, or null without opening hours. Bookings use the price of their hours.
  double? get preco =>
      disponibilidades.isEmpty
          ? null
          : disponibilidades.map((h) => h.preco).reduce((a, b) => a < b ? a : b);

  /// [diaSemana] as in [DateTime.weekday]: 1 is Monday, 7 is Sunday.
  List<Disponibilidade> horarios(int diaSemana) =>
      disponibilidades.where((h) => h.diaSemana == diaSemana % 7 + 1).toList();

  List<Disponibilidade> horariosDoDia(DateTime dia) => horarios(dia.weekday);
}
