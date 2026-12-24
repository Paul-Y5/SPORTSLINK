/// Reservation state enumeration matching backend.
enum EstadoReserva {
  pendente,
  confirmada,
  cancelada,
}

/// Reservation model compatible with backend API.
class Reserva {
  final int id;
  final int campoId;
  final int jogadorId;
  final DateTime data;
  final String horaInicio;
  final String horaFim;
  final double? totalPagamento;
  EstadoReserva estado;
  final String? descricao;
  final DateTime? createdAt;

  Reserva({
    required this.id,
    required this.campoId,
    required this.jogadorId,
    required this.data,
    required this.horaInicio,
    required this.horaFim,
    this.totalPagamento,
    this.estado = EstadoReserva.pendente,
    this.descricao,
    this.createdAt,
  });

  /// Create from backend JSON response
  factory Reserva.fromJson(Map<String, dynamic> json) {
    return Reserva(
      id: json['id'] as int,
      campoId: json['campo_id'] as int,
      jogadorId: json['jogador_id'] as int,
      data: DateTime.parse(json['data'] as String),
      horaInicio: json['hora_inicio'] as String,
      horaFim: json['hora_fim'] as String,
      totalPagamento: (json['total_pagamento'] as num?)?.toDouble(),
      estado: _parseEstado(json['estado'] as String?),
      descricao: json['descricao'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  /// Parse estado string to enum
  static EstadoReserva _parseEstado(String? estado) {
    switch (estado?.toLowerCase()) {
      case 'confirmada':
        return EstadoReserva.confirmada;
      case 'cancelada':
        return EstadoReserva.cancelada;
      default:
        return EstadoReserva.pendente;
    }
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'campo_id': campoId,
      'data': data.toIso8601String().split('T')[0],
      'hora_inicio': horaInicio,
      'hora_fim': horaFim,
      'descricao': descricao,
    };
  }

  /// Check if reservation is paid
  bool get isPaid => estado == EstadoReserva.confirmada;

  /// Check if reservation can be cancelled
  bool get canCancel => estado == EstadoReserva.pendente;

  @override
  String toString() {
    return 'Reserva{id: $id, campoId: $campoId, data: $data, estado: $estado}';
  }
}