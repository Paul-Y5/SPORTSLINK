import 'package:latlong2/latlong.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/campo_pub.dart';
import 'package:sports_link/models/ponto.dart';
import 'package:sports_link/utils/formatos.dart';

/// Sports field. Either a [CampoPub], free to use, or a [CampoPriv], which is booked.
abstract class Campo {
  final int id;
  final String nome;
  final String? endereco;
  final double? comprimento; // m
  final double? largura; // m
  final String? descricao;
  final Ponto ponto;

  Campo.deJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      nome = json['nome'] as String? ?? '',
      endereco = json['endereco'] as String?,
      comprimento = (json['comprimento'] as num?)?.toDouble(),
      largura = (json['largura'] as num?)?.toDouble(),
      descricao = json['descricao'] as String?,
      ponto = Ponto.fromJson(json['ponto']);

  factory Campo.fromJson(Map<String, dynamic> json) =>
      json['tipo'] == 'privado' ? CampoPriv.fromJson(json) : CampoPub.fromJson(json);

  LatLng get local => LatLng(ponto.latitude, ponto.longitude);

  double kmDe(LatLng outro) => const Distance().as(LengthUnit.Meter, local, outro) / 1000;
}

enum TipoCampo { todos, privado, publico }

/// Fields of a kind whose name or address has [pesquisa], nearest first when [perto] is known
/// and by name otherwise.
List<Campo> filtrarCampos(
  List<Campo> campos, {
  String pesquisa = '',
  TipoCampo tipo = TipoCampo.todos,
  LatLng? perto,
}) {
  final texto = semAcentos(pesquisa.trim());
  return campos
      .where(
        (c) => switch (tipo) {
          TipoCampo.todos => true,
          TipoCampo.privado => c is CampoPriv,
          TipoCampo.publico => c is CampoPub,
        },
      )
      .where((c) => semAcentos('${c.nome} ${c.endereco ?? ''}').contains(texto))
      .toList()
    ..sort(
      (a, b) =>
          perto == null
              ? semAcentos(a.nome).compareTo(semAcentos(b.nome))
              : a.kmDe(perto).compareTo(b.kmDe(perto)),
    );
}
