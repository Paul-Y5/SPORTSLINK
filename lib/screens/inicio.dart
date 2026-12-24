import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/controllers/navegacao.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/models/reserva.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/services/reservas.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/weather_fetch.dart';
import 'package:sports_link/widgets/card_partida.dart';
import 'package:sports_link/widgets/card_reserva.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/logotipo.dart';

typedef _Dados = ({List<Partida> minhas, List<Partida> abertas, List<ReservaComCampo> reservas});

/// What comes next for the user, and the way into the two main tasks.
class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  Future<_Dados> _carregar() async {
    final api = ApiService();
    final (minhas, abertas, reservas) = await (
      api.getPartidas(minhas: true),
      api.getPartidas(),
      carregarReservas(),
    ).wait.onError<ParallelWaitError>((e, _) => throw _primeiroErro(e));
    return (minhas: lerPartidas(minhas), abertas: lerPartidas(abertas), reservas: reservas);
  }

  static Object _primeiroErro(ParallelWaitError e) {
    final (AsyncError? a, AsyncError? b, AsyncError? c) = e.errors;
    return (a ?? b ?? c)!.error;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Cabecalho(),
        Expanded(child: Carregador<_Dados>(carregar: _carregar, construir: _construir)),
      ],
    ),
  );

  /// The card of the first booking or match still to come.
  static Widget? _proximo(_Dados dados) {
    final agora = DateTime.now();
    final proximos = [
      for (final r in dados.reservas)
        if (r.reserva.estado != EstadoReserva.cancelada && r.reserva.fim.isAfter(agora))
          (inicio: r.reserva.inicio, card: CardReserva(r) as Widget),
      for (final p in dados.minhas)
        if (p.estado == EstadoPartida.porComecar || p.estado == EstadoPartida.aDecorrer)
          (inicio: p.inicio, card: CardPartida(partida: p)),
    ]..sort((a, b) => a.inicio.compareTo(b.inicio));
    return proximos.firstOrNull?.card;
  }

  Widget _construir(BuildContext context, _Dados dados) {
    final navegacao = context.read<Navegacao>();
    final perto = context.watch<Localizacao>().posicao;
    final eu = context.watch<UserProvider>().user?.id;
    final proximo = _proximo(dados);
    final abertas = dados.abertas.where((p) => !p.temJogador(eu) && p.lugares > 0).take(3);
    final titulo = Theme.of(context).textTheme.titleLarge;

    return ListView(
      padding: const EdgeInsets.all(margem),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Text('O teu próximo jogo', style: titulo),
        const SizedBox(height: 12),
        proximo ??
            Text(
              'Ainda não tens nada marcado. Reserva um campo ou junta-te a uma partida.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => navegacao.abrir(context, Separador.campos),
          icon: const Icon(Icons.event_available),
          label: const Text('Reservar um campo'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => navegacao.abrir(context, Separador.partidas),
          icon: const Icon(Icons.sports_soccer),
          label: const Text('Encontrar uma partida'),
        ),
        if (abertas.isNotEmpty) ...[
          const SizedBox(height: 32),
          Text('Partidas com lugar', style: titulo),
          for (final p in abertas) ...[
            const SizedBox(height: 12),
            CardPartida(partida: p, perto: perto),
          ],
        ],
      ],
    );
  }
}

/// Greeting and weather over a photo, darkened so that the text can always be read.
class _Cabecalho extends StatelessWidget {
  const _Cabecalho();

  @override
  Widget build(BuildContext context) {
    final nome = context.select<UserProvider, String>((u) => u.user?.primeiroNome ?? '');
    return DecoratedBox(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('img/jogo.jpg'),
          fit: BoxFit.cover,
          alignment: Alignment(0, 0.35),
          colorFilter: ColorFilter.mode(Color(0xB3000000), BlendMode.darken),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(margem, 16, margem, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SimboloSL(altura: 36),
              const SizedBox(height: 24),
              Text('Olá, $nome', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              const _LinhaDoTempo(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinhaDoTempo extends StatefulWidget {
  const _LinhaDoTempo();

  @override
  State<_LinhaDoTempo> createState() => _LinhaDoTempoState();
}

class _LinhaDoTempoState extends State<_LinhaDoTempo> {
  LatLng? _onde;
  Tempo? _tempo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final posicao = context.watch<Localizacao>().posicao;
    if (posicao == null || posicao == _onde) return;
    _onde = posicao;
    WeatherFetch().fetchWeather(posicao.latitude, posicao.longitude).then((tempo) {
      if (mounted) setState(() => _tempo = tempo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizacao = context.watch<Localizacao>();
    final tempo = _tempo;
    if (localizacao.posicao == null) {
      return TextButton.icon(
        style: TextButton.styleFrom(padding: const EdgeInsets.only(right: 12)),
        onPressed:
            localizacao.aObter
                ? null
                : () async {
                  final aviso = await localizacao.pedir();
                  if (aviso != null && context.mounted) avisar(context, aviso);
                },
        icon: const Icon(Icons.my_location),
        label: Text(
          localizacao.aObter ? 'A obter a localização' : 'Ver o tempo e campos perto de mim',
        ),
      );
    }
    return SizedBox(
      height: 48,
      child:
          tempo == null
              ? null
              : Row(
                children: [
                  Icon(tempo.icone, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${tempo.descricao}. ${tempo.bomParaJogar ? 'Bom para jogar ao ar livre.' : 'Melhor jogar num campo coberto.'}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
    );
  }
}
