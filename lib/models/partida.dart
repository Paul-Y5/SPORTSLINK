import 'package:flutter/material.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/models/msg.dart';

/// Match state enumeration matching backend.
enum EstadoPartida {
  aguardando,
  andamento,
  finalizada,
}

/// Match type enumeration.
enum TipoPartida {
  publica,
  privada,
}

/// Match model compatible with backend API.
class Partida {
  final int id;
  final int campoId;
  DateTime dataHora;
  int? duracao;
  int noJogadores;
  int maxJogadores;
  String? resultado;
  EstadoPartida estado;
  TipoPartida tipo;
  
  Campo? campo;
  List<Jogador>? jogadores;
  List<Msg>? chat;

  Partida({
    required this.id,
    required this.campoId,
    required this.dataHora,
    this.duracao,
    this.noJogadores = 0,
    this.maxJogadores = 10,
    this.resultado,
    required this.estado,
    this.tipo = TipoPartida.publica,
    this.campo,
    this.jogadores,
    this.chat,
  });

  /// Create from backend JSON response
  factory Partida.fromJson(Map<String, dynamic> json) {
    return Partida(
      id: json['id'] as int,
      campoId: json['campo_id'] as int,
      dataHora: DateTime.parse(json['data_hora'] as String),
      duracao: json['duracao'] as int?,
      noJogadores: json['no_jogadores'] as int? ?? 0,
      maxJogadores: json['max_jogadores'] as int? ?? 10,
      resultado: json['resultado'] as String?,
      estado: _parseEstado(json['estado'] as String?),
      tipo: json['tipo'] == 'privada' ? TipoPartida.privada : TipoPartida.publica,
      campo: json['campo'] != null ? Campo.fromJson(json['campo']) : null,
      jogadores: json['jogadores'] != null
          ? (json['jogadores'] as List).map((j) => Jogador.fromJson(j)).toList()
          : null,
    );
  }

  /// Parse estado string to enum
  static EstadoPartida _parseEstado(String? estado) {
    switch (estado?.toLowerCase()) {
      case 'andamento':
        return EstadoPartida.andamento;
      case 'finalizada':
        return EstadoPartida.finalizada;
      default:
        return EstadoPartida.aguardando;
    }
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'campo_id': campoId,
      'data_hora': dataHora.toIso8601String(),
      'duracao': duracao,
      'max_jogadores': maxJogadores,
    };
  }

  /// Get date portion
  DateTime get data => DateTime(dataHora.year, dataHora.month, dataHora.day);
  
  /// Get time portion
  TimeOfDay get hora => TimeOfDay(hour: dataHora.hour, minute: dataHora.minute);

  /// Check if match has space for more players
  bool get temVaga => noJogadores < maxJogadores;

  /// Get remaining slots
  int get vagasRestantes => maxJogadores - noJogadores;

  @override
  String toString() {
    return 'Partida{id: $id, campoId: $campoId, dataHora: $dataHora, estado: $estado}';
  }

  @override
  bool operator == (Object other) {
    if (identical(this, other)) return true;
    if (other is! Partida) return false;
    return id == other.id;
  }

  @override
  int get hashCode => id.hashCode;

  void setEstado(EstadoPartida novoEstado) {
    estado = novoEstado;
  }
}
