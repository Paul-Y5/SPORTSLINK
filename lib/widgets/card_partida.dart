import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/partida_page.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/estados.dart';

/// Players in the match out of the places it has.
class Lotacao extends StatelessWidget {
  final Partida partida;

  const Lotacao(this.partida, {super.key});

  @override
  Widget build(BuildContext context) {
    final lugares = partida.lugares;
    final porComecar = partida.estado == EstadoPartida.porComecar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Medidor(partida.jogadores.length / partida.maxJogadores),
        const SizedBox(height: 6),
        Text(
          [
            '${partida.jogadores.length} de ${partida.maxJogadores} jogadores',
            if (porComecar)
              lugares == 0 ? 'completa' : plural(lugares, 'lugar livre', 'lugares livres'),
          ].join(' · '),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class CardPartida extends StatelessWidget {
  final Partida partida;
  final LatLng? perto;

  const CardPartida({super.key, required this.partida, this.perto});

  @override
  Widget build(BuildContext context) {
    final estado = switch (partida.estado) {
      EstadoPartida.porComecar => null,
      EstadoPartida.aDecorrer => const Estado(Icons.play_circle_outline, 'A decorrer', corBom),
      EstadoPartida.terminada => const Estado(Icons.check_circle_outline, 'Terminada', corBom),
      EstadoPartida.naoRealizada => const Estado(
        Icons.remove_circle_outline,
        'Não se realizou',
        corNeutro,
      ),
    };
    final km =
        perto == null ? null : const Distance().as(LengthUnit.Meter, partida.local, perto!) / 1000;
    return Card(
      child: InkWell(
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PartidaPage(partida: partida)),
            ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(quando(partida.inicio), style: Theme.of(context).textTheme.titleMedium),
              Detalhe(Icons.place_outlined, partida.campoNome),
              Detalhe(
                Icons.schedule,
                [duracao(partida.duracao), if (km != null) 'a ${distancia(km)} de ti'].join(' · '),
              ),
              const SizedBox(height: 12),
              if (estado != null) estado else Lotacao(partida),
            ],
          ),
        ),
      ),
    );
  }
}
