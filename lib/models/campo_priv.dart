import 'package:flutter/material.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/ponto.dart';
import 'package:sports_link/models/reserva.dart';

class CampoPriv extends Campo {
  int idArrendador;
  double preco;
  Map<String, List<TimeOfDay>> diasFuncionamento;
  Map<DateTime, List<Reserva>> reservas = {};

  CampoPriv({
    required this.idArrendador,
    required super.id,
    super.idPonto,
    super.idMapa,
    required super.nome,
    super.comprimento,
    super.largura,
    super.ocupado,
    super.descricao,
    required super.ponto,
    super.imagem,
    required this.preco,
    required this.diasFuncionamento,
  }) : super(tipo: 'privado');

  factory CampoPriv.fromJson(Map<String, dynamic> json) {
    // Parse dias funcionamento
    Map<String, List<TimeOfDay>> parsedDias = {};
    final diasJson = json['dias_funcionamento'] ?? json['DiasFuncionamento'];
    if (diasJson != null && diasJson is Map<String, dynamic>) {
      parsedDias = diasJson.map(
        (key, value) => MapEntry(
          key,
          (value as List<dynamic>).map((time) {
            if (time is String) {
              final dateTime = DateTime.parse(time);
              return TimeOfDay.fromDateTime(dateTime);
            }
            return const TimeOfDay(hour: 0, minute: 0);
          }).toList(),
        ),
      );
    }

    return CampoPriv(
      idArrendador: json['id_arrendador'] as int? ?? json['ID_Arrendador'] as int? ?? 0,
      id: json['id'] as int? ?? json['ID'] as int,
      idPonto: json['id_ponto'] as int? ?? json['ID_Ponto'] as int?,
      idMapa: json['id_mapa'] as int? ?? json['ID_Mapa'] as int?,
      nome: json['nome'] as String? ?? json['Nome'] as String? ?? '',
      comprimento: (json['comprimento'] as num?)?.toDouble() ?? (json['Comprimento'] as num?)?.toDouble(),
      largura: (json['largura'] as num?)?.toDouble() ?? (json['Largura'] as num?)?.toDouble(),
      ocupado: json['ocupado'] as bool? ?? json['Ocupado'] as bool? ?? false,
      descricao: json['descricao'] as String? ?? json['Descricao'] as String?,
      ponto: json['ponto'] != null
          ? Ponto.fromJson(json['ponto'])
          : (json['Ponto'] != null ? Ponto.fromJson(json['Ponto']) : Ponto.defaultInstance()),
      preco: (json['preco'] as num?)?.toDouble() ?? (json['Preco'] as num?)?.toDouble() ?? 0.0,
      diasFuncionamento: parsedDias,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final base = super.toJson();
    base['id_arrendador'] = idArrendador;
    base['preco'] = preco;
    base['dias_funcionamento'] = diasFuncionamento.map(
      (key, value) => MapEntry(
        key,
        value.map((time) {
          final now = DateTime.now();
          final dateTime = DateTime(
            now.year,
            now.month,
            now.day,
            time.hour,
            time.minute,
          );
          return dateTime.toIso8601String();
        }).toList(),
      ),
    );
    return base;
  }

  @override
  String toString() {
    return 'CampoPriv(${super.toString()}, idArrendador: $idArrendador, preco: $preco)';
  }
}
