import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/ponto.dart';

class CampoPub extends Campo {
  String entidadePublicaResp;
  bool partidaEmCurso;

  CampoPub({
    required this.entidadePublicaResp,
    this.partidaEmCurso = false,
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
  }) : super(tipo: 'publico');

  factory CampoPub.fromJson(Map<String, dynamic> json) {
    return CampoPub(
      id: json['id'] as int? ?? json['ID'] as int,
      idPonto: json['id_ponto'] as int? ?? json['ID_Ponto'] as int?,
      idMapa: json['id_mapa'] as int? ?? json['ID_Mapa'] as int?,
      nome: json['nome'] as String? ?? json['Nome'] as String? ?? '',
      comprimento: (json['comprimento'] as num?)?.toDouble() ?? (json['Comprimento'] as num?)?.toDouble(),
      largura: (json['largura'] as num?)?.toDouble() ?? (json['Largura'] as num?)?.toDouble(),
      ocupado: json['ocupado'] as bool? ?? (json['Ocupado'] == 1),
      descricao: json['descricao'] as String? ?? json['Descricao'] as String?,
      imagem: json['imagem'] as String? ?? json['Imagem'] as String?,
      entidadePublicaResp: json['entidade_publica_resp'] as String? ?? json['Entidade_publica_resp'] as String? ?? '',
      ponto: json['ponto'] != null
          ? Ponto.fromJson(json['ponto'])
          : (json['Ponto'] != null ? Ponto.fromJson(json['Ponto']) : Ponto.defaultInstance()),
      partidaEmCurso: json['partida_em_curso'] as bool? ?? json['Partida_em_curso'] == true,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final base = super.toJson();
    base['entidade_publica_resp'] = entidadePublicaResp;
    base['partida_em_curso'] = partidaEmCurso;
    return base;
  }

  @override
  String toString() {
    return 'CampoPub(${super.toString()}, entidadePublicaResp: $entidadePublicaResp, partidaEmCurso: $partidaEmCurso)';
  }
}
