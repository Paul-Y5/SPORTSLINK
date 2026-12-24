import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/campo_pub.dart';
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

  /// Create the right kind of field from the backend JSON response
  factory Campo.fromJson(Map<String, dynamic> json) =>
      json['tipo'] == 'privado' ? CampoPriv.fromJson(json) : CampoPub.fromJson(json);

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