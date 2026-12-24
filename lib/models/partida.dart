import 'package:latlong2/latlong.dart';
import 'package:sports_link/models/ponto.dart';

/// Someone in a match, as other players see them.
typedef Participante = ({int id, String nome, int nivel});

enum EstadoPartida { porComecar, aDecorrer, terminada, naoRealizada }

/// Open match on a public field.
class Partida {
  final int id;
  final int campoId;
  final String campoNome;
  final Ponto _ponto;
  final DateTime inicio;
  final int duracao; // minutes
  final int maxJogadores;
  final List<Participante> jogadores;

  Partida.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      campoId = json['campo_id'] as int,
      campoNome = json['campo']['nome'] as String,
      _ponto = Ponto.fromJson(json['campo']['ponto']),
      inicio = DateTime.parse(json['data_hora'] as String),
      duracao = json['duracao'] as int? ?? 60,
      maxJogadores = json['max_jogadores'] as int,
      jogadores = [
        for (final j in json['jogadores'])
          (id: j['id'] as int, nome: j['nome'] as String, nivel: j['level'] as int),
      ];

  LatLng get local => LatLng(_ponto.latitude, _ponto.longitude);
  DateTime get fim => inicio.add(Duration(minutes: duracao));
  int get lugares => maxJogadores - jogadores.length;

  bool temJogador(int? id) => jogadores.any((j) => j.id == id);

  EstadoPartida get estado {
    final agora = DateTime.now();
    if (agora.isBefore(inicio)) return EstadoPartida.porComecar;
    if (jogadores.length < 2) return EstadoPartida.naoRealizada; // nobody else came
    return agora.isBefore(fim) ? EstadoPartida.aDecorrer : EstadoPartida.terminada;
  }
}

List<Partida> lerPartidas(Map<String, dynamic> resposta) => [
  for (final json in resposta['partidas']) Partida.fromJson(json),
];
