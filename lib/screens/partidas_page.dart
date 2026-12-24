import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/criar_partida.dart';
import 'package:sports_link/screens/list_campos.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/widgets/card_partida.dart';
import 'package:sports_link/widgets/estados.dart';

/// Open matches to join, and the user's own.
class PartidasPage extends StatelessWidget {
  const PartidasPage({super.key});

  Future<void> _criar(BuildContext context) async {
    final campo = await Navigator.push<Campo>(
      context,
      MaterialPageRoute(builder: (_) => const ListCampos(escolher: true)),
    );
    if (campo == null || !context.mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => CriarPartidaPage(campo: campo)));
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Partidas'),
        bottom: const TabBar(tabs: [Tab(text: 'Abertas'), Tab(text: 'As minhas')]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.black,
        onPressed: () => _criar(context),
        icon: const Icon(Icons.add),
        label: const Text('Criar partida'),
      ),
      body: const TabBarView(children: [_Partidas(minhas: false), _Partidas(minhas: true)]),
    ),
  );
}

class _Partidas extends StatefulWidget {
  final bool minhas;

  const _Partidas({required this.minhas});

  @override
  State<_Partidas> createState() => _PartidasState();
}

class _PartidasState extends State<_Partidas> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Carregador<List<Partida>>(
      carregar: () async => lerPartidas(await ApiService().getPartidas(minhas: widget.minhas)),
      construir: _construir,
    );
  }

  Widget _construir(BuildContext context, List<Partida> partidas) {
    if (partidas.isEmpty) {
      return ListaVazia(
        child:
            widget.minhas
                ? const EstadoVazio(
                  icone: Icons.sports_soccer,
                  titulo: 'Ainda não jogaste nenhuma partida',
                  texto: 'As partidas que criares ou em que entrares aparecem aqui.',
                )
                : const EstadoVazio(
                  icone: Icons.sports_soccer,
                  titulo: 'Ainda não há partidas abertas',
                  texto: 'Cria uma num campo público e os outros jogadores podem juntar-se.',
                ),
      );
    }
    final perto = context.watch<Localizacao>().posicao;
    bool ativa(Partida p) =>
        p.estado == EstadoPartida.aDecorrer || p.estado == EstadoPartida.porComecar;
    final proximas = partidas.where(ativa);
    final anteriores = partidas.where((p) => !ativa(p)).toList().reversed;
    final titulo = Theme.of(context).textTheme.titleMedium;
    return ListView(
      // Room for the button over the last card
      padding: const EdgeInsets.fromLTRB(margem, margem, margem, 96),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        for (final p in proximas)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CardPartida(partida: p, perto: perto),
          ),
        if (anteriores.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
            child: Text('Anteriores', style: titulo),
          ),
        for (final p in anteriores)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: CardPartida(partida: p)),
      ],
    );
  }
}
