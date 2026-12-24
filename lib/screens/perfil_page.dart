import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/editar_perfil.dart';
import 'package:sports_link/screens/list_amigos_page.dart';
import 'package:sports_link/screens/settings_help.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/estados.dart';

/// The signed-in user's own profile.
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  Future<({Jogador jogador, int jogadas, int amigos})> _carregar() async {
    final api = ApiService();
    final [perfil, partidas, amigos] = await Future.wait<dynamic>([
      api.getCurrentUser(),
      api.getPartidas(minhas: true),
      api.getAmigos(),
    ]);
    return (
      jogador: Jogador.fromJson(perfil),
      jogadas: lerPartidas(partidas).where((p) => p.estado == EstadoPartida.terminada).length,
      amigos: (amigos as List).length,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Perfil'),
      actions: [
        IconButton(
          tooltip: 'Editar perfil',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => _abrir(context, const EditarPerfilPage()),
        ),
        IconButton(
          tooltip: 'Definições',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => _abrir(context, const DefinicoesPage()),
        ),
      ],
    ),
    body: Carregador(
      carregar: _carregar,
      construir: (context, dados) {
        // Shows an edit at once, before the lists load again
        final eu = context.watch<UserProvider>().user;
        final jogador = dados.jogador;
        return ListView(
          padding: const EdgeInsets.all(margem),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            CabecalhoJogador(jogador),
            const SizedBox(height: 24),
            Nivel(jogador),
            const SizedBox(height: 24),
            Row(
              spacing: 12,
              children: [
                Expanded(child: _Numero(dados.jogadas, 'partida jogada', 'partidas jogadas')),
                Expanded(
                  child: _Numero(
                    dados.amigos,
                    'amigo',
                    'amigos',
                    onTap: () => _abrir(context, const ListAmigosPage()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SobreJogador(eu ?? jogador, proprio: true),
          ],
        );
      },
    ),
  );

  static void _abrir(BuildContext context, Widget ecra) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => ecra));
}

class CabecalhoJogador extends StatelessWidget {
  final Jogador jogador;

  const CabecalhoJogador(this.jogador, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Avatar(jogador.nome, raio: 32),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(jogador.nome, style: Theme.of(context).textTheme.headlineSmall),
            if (jogador.nacionalidade?.isNotEmpty ?? false)
              Text(jogador.nacionalidade!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    ],
  );
}

/// Level and how close the next one is.
class Nivel extends StatelessWidget {
  final Jogador jogador;

  const Nivel(this.jogador, {super.key});

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Nível ${jogador.nivel}', style: texto.titleLarge),
        const SizedBox(height: 8),
        Medidor(jogador.progressToNextLevel),
        const SizedBox(height: 8),
        Text(
          'Faltam ${jogador.xpProximoNivel - jogador.xp} XP para o nível ${jogador.nivel + 1}',
          style: texto.bodyMedium,
        ),
        Text(
          'Cada partida jogada com outros vale 50 XP.',
          style: texto.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Numero extends StatelessWidget {
  final int numero;
  final String um, varios;
  final VoidCallback? onTap;

  const _Numero(this.numero, this.um, this.varios, {this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    label: plural(numero, um, varios),
    excludeSemantics: true,
    onTap: onTap,
    child: Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$numero', style: Theme.of(context).textTheme.headlineMedium),
                    Text(numero == 1 ? um : varios),
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    ),
  );
}

/// What the player wrote about themselves, body measures and achievements.
class SobreJogador extends StatelessWidget {
  final Jogador jogador;
  final bool proprio;

  const SobreJogador(this.jogador, {super.key, this.proprio = false});

  static String _decimal(double n, int casas) =>
      n.toStringAsFixed(casas).replaceAll('.', ',').replaceFirst(RegExp(r',0+$'), '');

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final descricao = jogador.descricao?.trim() ?? '';
    final factos = [
      if (jogador.idade != null) plural(jogador.idade!, 'ano', 'anos'),
      if (jogador.altura != null) '${_decimal(jogador.altura!, 2)} m',
      if (jogador.peso != null) '${_decimal(jogador.peso!, 1)} kg',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (descricao.isNotEmpty || proprio) ...[
          Text('Sobre', style: texto.titleLarge),
          const SizedBox(height: 8),
          Text(
            descricao.isNotEmpty
                ? descricao
                : 'Diz aos outros jogadores em que posição jogas e quando costumas jogar.',
            style: texto.bodyLarge,
          ),
        ],
        if (factos.isNotEmpty) ...[
          Detalhe(Icons.person_outline, factos.join(' · ')),
          if (proprio) const Detalhe(Icons.lock_outline, 'Só tu vês a idade, a altura e o peso'),
        ],
        if (jogador.conquistas.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Conquistas', style: texto.titleLarge),
          for (final c in jogador.conquistas)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.emoji_events_outlined, color: Colors.orange),
              title: Text(c.nome),
              subtitle: Text(c.descricao),
            ),
        ],
      ],
    );
  }
}
