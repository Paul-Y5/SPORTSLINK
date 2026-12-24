import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/jogador_page.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/card_partida.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/mapa.dart';

/// One match: where, when, who plays, and joining or leaving.
class PartidaPage extends StatefulWidget {
  final Partida partida;

  const PartidaPage({super.key, required this.partida});

  @override
  State<PartidaPage> createState() => _PartidaPageState();
}

class _PartidaPageState extends State<PartidaPage> {
  final _api = ApiService();
  late Partida _partida = widget.partida;
  bool _aEnviar = false;

  @override
  void initState() {
    super.initState();
    _atualizar();
  }

  /// The list may be some minutes old.
  Future<void> _atualizar() async {
    try {
      final partida = Partida.fromJson(await _api.getPartida(_partida.id));
      if (mounted) setState(() => _partida = partida);
    } catch (e) {
      if (!mounted) return;
      avisar(context, mensagemDeErro(e));
      // Deleted when the last player left
      if (e is ApiException && e.statusCode == 404) Navigator.pop(context);
    }
  }

  Future<void> _entrar() async {
    setState(() => _aEnviar = true);
    try {
      final partida = Partida.fromJson(await _api.joinPartida(_partida.id));
      if (!mounted) return;
      setState(() => _partida = partida);
      avisar(context, 'Entraste na partida.');
    } catch (e) {
      if (!mounted) return;
      avisar(context, mensagemDeErro(e));
      if (e is ApiException) await _atualizar();
    }
    if (mounted) setState(() => _aEnviar = false);
  }

  Future<void> _sair() async {
    final unico = _partida.jogadores.length == 1;
    final sim = await confirmar(
      context,
      titulo: 'Sair da partida?',
      texto:
          unico
              ? 'És o único jogador, por isso a partida é cancelada.'
              : 'O teu lugar fica livre para outra pessoa.',
      acao: 'Sair',
      recusar: 'Ficar',
    );
    if (!sim || !mounted) return;
    setState(() => _aEnviar = true);
    try {
      await _api.leavePartida(_partida.id);
      if (!mounted) return;
      avisar(context, unico ? 'Partida cancelada.' : 'Saíste da partida.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _aEnviar = false);
      avisar(context, mensagemDeErro(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _partida;
    final eu = context.watch<UserProvider>().user?.id;
    final texto = Theme.of(context).textTheme;
    final estado = switch (p.estado) {
      EstadoPartida.porComecar => null,
      EstadoPartida.aDecorrer => 'A decorrer até às ${hora(p.fim)}',
      EstadoPartida.terminada => 'Esta partida já terminou',
      EstadoPartida.naoRealizada => 'Não se realizou por falta de jogadores',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Partida')),
      body: RefreshIndicator(
        onRefresh: _atualizar,
        child: ListView(
          padding: const EdgeInsets.all(margem),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Text(quando(p.inicio), style: texto.headlineSmall),
            const SizedBox(height: 4),
            Detalhe(Icons.place_outlined, p.campoNome),
            Detalhe(Icons.schedule, '${duracao(p.duracao)}, até às ${hora(p.fim)}'),
            if (estado != null) Detalhe(Icons.info_outline, estado),
            const SizedBox(height: 16),
            MiniMapa(
              nome: p.campoNome,
              local: p.local,
              utilizador: context.watch<Localizacao>().posicao,
            ),
            const SizedBox(height: 32),
            Text('Jogadores', style: texto.titleLarge),
            const SizedBox(height: 12),
            Lotacao(p),
            const SizedBox(height: 8),
            for (final j in p.jogadores)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(j.nome),
                title: Text(j.id == eu ? '${j.nome} (tu)' : j.nome),
                subtitle: Text('Nível ${j.nivel}'),
                trailing: j.id == eu ? null : const Icon(Icons.chevron_right),
                onTap:
                    j.id == eu
                        ? null
                        : () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => JogadorPage(id: j.id, nome: j.nome)),
                        ),
              ),
          ],
        ),
      ),
      bottomNavigationBar:
          p.estado != EstadoPartida.porComecar
              ? null
              : BarraDeAcao(
                child:
                    p.temJogador(eu)
                        ? OutlinedButton(
                          onPressed: _aEnviar ? null : _sair,
                          child: const Text('Sair da partida'),
                        )
                        : FilledButton(
                          onPressed: _aEnviar || p.lugares <= 0 ? null : _entrar,
                          child: Text(p.lugares <= 0 ? 'Partida completa' : 'Entrar na partida'),
                        ),
              ),
    );
  }
}
