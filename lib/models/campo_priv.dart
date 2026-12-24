import 'package:flutter/material.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/ponto.dart';
import 'package:sports_link/models/reserva.dart';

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
  static const _dias = [
    'Domingo',
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
  ];

  int idArrendador;

  /// Lowest hourly price. Bookings use the price of the chosen hours.
  double preco;

  /// Opening and closing time by day name, for display.
  Map<String, List<TimeOfDay>> diasFuncionamento;
  final List<Disponibilidade> disponibilidades;
  Map<DateTime, List<Reserva>> reservas = {};

  CampoPriv({
    required this.idArrendador,
    required super.id,
    super.idPonto,
    super.idMapa,
    required super.nome,
    super.endereco,
    super.comprimento,
    super.largura,
    super.ocupado,
    super.descricao,
    required super.ponto,
    super.imagem,
    required this.preco,
    required this.diasFuncionamento,
    this.disponibilidades = const [],
  }) : super(tipo: 'privado');

  factory CampoPriv.fromJson(Map<String, dynamic> json) {
    final horarios = [
      for (final item in json['disponibilidades'] as List<dynamic>? ?? [])
        Disponibilidade.fromJson(item),
    ];
    final dias = <String, List<TimeOfDay>>{};
    for (final h in horarios) {
      final dia = _dias[h.diaSemana - 1];
      dias[dia] = [dias[dia]?.first ?? _hora(h.abertura), _hora(h.fecho)];
    }
    final precos = horarios.map((h) => h.preco).toList()..sort();

    return CampoPriv(
      idArrendador: json['arrendador_id'] as int? ?? 0,
      id: json['id'] as int,
      nome: json['nome'] as String? ?? '',
      endereco: json['endereco'] as String?,
      comprimento: (json['comprimento'] as num?)?.toDouble(),
      largura: (json['largura'] as num?)?.toDouble(),
      ocupado: json['ocupado'] as bool? ?? false,
      descricao: json['descricao'] as String?,
      ponto: json['ponto'] != null ? Ponto.fromJson(json['ponto']) : Ponto.defaultInstance(),
      preco: precos.isEmpty ? 0 : precos.first,
      diasFuncionamento: dias,
      disponibilidades: horarios,
    );
  }

  static TimeOfDay _hora(String hora) =>
      TimeOfDay(hour: int.parse(hora.substring(0, 2)), minute: int.parse(hora.substring(3, 5)));

  List<Disponibilidade> horariosDoDia(DateTime dia) =>
      disponibilidades.where((h) => h.diaSemana == dia.weekday % 7 + 1).toList();

  @override
  String toString() {
    return 'CampoPriv(${super.toString()}, idArrendador: $idArrendador, preco: $preco)';
  }
}
