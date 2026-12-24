import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/campo_pub.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/criar_partida.dart';
import 'package:sports_link/screens/page_reserva.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/card_campo.dart';
import 'package:sports_link/widgets/card_partida.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/mapa.dart';

class CampoDetails extends StatelessWidget {
  final Campo campo;

  const CampoDetails({super.key, required this.campo});

  @override
  Widget build(BuildContext context) {
    final campo = this.campo;
    final perto = context.watch<Localizacao>().posicao;
    final medidas = [campo.comprimento, campo.largura].nonNulls.where((m) => m > 0);
    return Scaffold(
      appBar: AppBar(title: Text(campo.nome)),
      body: ListView(
        padding: const EdgeInsets.all(margem),
        children: [
          MiniMapa(nome: campo.nome, local: campo.local, utilizador: perto),
          const SizedBox(height: 16),
          Text(acessoDoCampo(campo), style: Theme.of(context).textTheme.titleLarge),
          if (campo.endereco?.isNotEmpty ?? false) Detalhe(Icons.place_outlined, campo.endereco!),
          if (perto != null)
            Detalhe(Icons.near_me_outlined, 'A ${distancia(campo.kmDe(perto))} de ti'),
          if (campo is CampoPub && campo.entidadePublicaResp.isNotEmpty)
            Detalhe(Icons.account_balance_outlined, campo.entidadePublicaResp),
          if (medidas.length == 2)
            Detalhe(Icons.straighten, '${medidas.map(_metros).join(' × ')} m'),
          if (campo.descricao?.isNotEmpty ?? false) ...[
            const SizedBox(height: 16),
            Text(campo.descricao!, style: Theme.of(context).textTheme.bodyLarge),
          ],
          const SizedBox(height: 32),
          if (campo is CampoPriv) _Horarios(campo) else _PartidasDoCampo(campo),
        ],
      ),
      bottomNavigationBar: BarraDeAcao(
        child:
            campo is CampoPriv
                ? FilledButton(
                  onPressed:
                      campo.disponibilidades.isEmpty
                          ? null
                          : () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PageReserva(campo: campo)),
                          ),
                  child: const Text('Reservar'),
                )
                : FilledButton(
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CriarPartidaPage(campo: campo)),
                      ),
                  child: const Text('Criar partida aqui'),
                ),
      ),
    );
  }

  static String _metros(double m) =>
      m == m.roundToDouble() ? '${m.toInt()}' : '$m'.replaceAll('.', ',');
}

/// Opening hours and price for each day of the week.
class _Horarios extends StatelessWidget {
  static const _dias = [
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
    'Domingo',
  ];

  final CampoPriv campo;

  const _Horarios(this.campo);

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final apagado = texto.bodyLarge?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final variosPrecos = {for (final h in campo.disponibilidades) h.preco}.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Horário', style: texto.titleLarge),
        const SizedBox(height: 8),
        for (final (i, nome) in _dias.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              children: [
                Text(nome, style: texto.bodyLarge),
                if (campo.horarios(i + 1).isEmpty)
                  Text('Fechado', style: apagado)
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final h in campo.horarios(i + 1))
                        Text(
                          '${h.abertura} – ${h.fecho}'
                          '${variosPrecos ? ' · ${preco(h.preco)}/h' : ''}',
                          style: texto.bodyLarge,
                        ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PartidasDoCampo extends StatelessWidget {
  final Campo campo;

  const _PartidasDoCampo(this.campo);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Próximas partidas', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      _Lista(campo),
    ],
  );
}

/// Inside the page's own scroll, so it cannot use [Carregador], which is a scroll of its own.
class _Lista extends StatefulWidget {
  final Campo campo;

  const _Lista(this.campo);

  @override
  State<_Lista> createState() => _ListaState();
}

class _ListaState extends State<_Lista> {
  late Future<List<Partida>> _partidas = _carregar();

  @override
  void initState() {
    super.initState();
    ApiService.alteracoes.addListener(_recarregar);
  }

  @override
  void dispose() {
    ApiService.alteracoes.removeListener(_recarregar);
    super.dispose();
  }

  void _recarregar() => setState(() {
    _partidas = _carregar();
  });

  Future<List<Partida>> _carregar() async =>
      lerPartidas(
        await ApiService().getPartidas(),
      ).where((p) => p.campoId == widget.campo.id).toList();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _partidas,
    builder: (context, estado) {
      if (estado.hasError) {
        return EstadoErro(mensagem: mensagemDeErro(estado.error!), repetir: _recarregar);
      }
      final partidas = estado.data;
      if (partidas == null) return const Card(child: SizedBox(height: 96));
      if (partidas.isEmpty) {
        return Text(
          'Nenhuma partida marcada. Cria uma e os outros jogadores podem juntar-se.',
          style: Theme.of(context).textTheme.bodyLarge,
        );
      }
      return Column(spacing: 12, children: [for (final p in partidas) CardPartida(partida: p)]);
    },
  );
}
