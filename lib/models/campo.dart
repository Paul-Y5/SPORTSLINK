import 'package:sports_link/models/desportos.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/models/ponto.dart';

/// Sports field model compatible with backend API.
/// Base class for CampoPub and CampoPriv.
class Campo {
  final int id;
  final int? idPonto;  // ID do ponto geográfico
  final int? idMapa;   // ID do mapa
  final String nome;
  final String? endereco;
  final double? comprimento;
  final double? largura;
  bool ocupado;
  final String? descricao;
  final String tipo; // 'publico' or 'privado'
  final Ponto ponto;
  final String imagem;
  
  Partida? partida;
  List<Desportos> desportos = [];

  Campo({
    required this.id,
    this.idPonto,
    this.idMapa,
    required this.nome,
    this.endereco,
    this.comprimento,
    this.largura,
    this.ocupado = false,
    this.descricao,
    this.tipo = 'publico',
    required this.ponto,
    this.partida,
    String? imagem,
  }) : imagem = imagem ?? 'img/icon_campo.jpg';

  /// Create from backend JSON response
  factory Campo.fromJson(Map<String, dynamic> json) {
    return Campo(
      id: json['id'] as int? ?? json['ID'] as int,
      idPonto: json['id_ponto'] as int? ?? json['ID_Ponto'] as int?,
      idMapa: json['id_mapa'] as int? ?? json['ID_Mapa'] as int?,
      nome: json['nome'] as String? ?? json['Nome'] as String? ?? '',
      endereco: json['endereco'] as String?,
      comprimento: (json['comprimento'] as num?)?.toDouble() ?? (json['Comprimento'] as num?)?.toDouble(),
      largura: (json['largura'] as num?)?.toDouble() ?? (json['Largura'] as num?)?.toDouble(),
      ocupado: json['ocupado'] as bool? ?? json['Ocupado'] as bool? ?? false,
      descricao: json['descricao'] as String? ?? json['Descricao'] as String?,
      tipo: json['tipo'] as String? ?? 'publico',
      ponto: json['ponto'] != null
          ? Ponto.fromJson(json['ponto'])
          : (json['Ponto'] != null ? Ponto.fromJson(json['Ponto']) : Ponto.defaultInstance()),
      imagem: json['imagem'] as String? ?? json['Imagem'] as String? ?? 'img/icon_campo.jpg',
    );
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_ponto': idPonto,
      'id_mapa': idMapa,
      'nome': nome,
      'endereco': endereco,
      'comprimento': comprimento,
      'largura': largura,
      'ocupado': ocupado,
      'descricao': descricao,
      'tipo': tipo,
      'ponto': ponto.toJson(),
    };
  }

  @override
  String toString() {
    return 'Campo{id: $id, nome: $nome, tipo: $tipo, ocupado: $ocupado}';
  }

  // Getters
  String get getNome => nome;
  double? get getComprimento => comprimento;
  double? get getLargura => largura;
  bool get getOcupado => ocupado;
  String? get getDescricao => descricao;
  int get getId => id;
  Ponto get getPonto => ponto;

  void setPartida(Partida partida) {
    this.partida = partida;
  }

  void setDesportos(List<Desportos> desportos) {
    this.desportos = desportos;
  }
}