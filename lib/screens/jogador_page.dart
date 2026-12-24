import 'package:flutter/material.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/screens/perfil_page.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/widgets/estados.dart';

/// Another player's public profile, with the option to add or remove them as a friend.
class JogadorPage extends StatelessWidget {
  final int id;
  final String nome;

  const JogadorPage({super.key, required this.id, required this.nome});

  Future<({Jogador jogador, bool amigo})> _carregar() async {
    final api = ApiService();
    final [perfil, amigos] = await Future.wait<dynamic>([api.getUser(id), api.getAmigos()]);
    return (jogador: Jogador.fromJson(perfil), amigo: (amigos as List).any((a) => a['id'] == id));
  }

  Future<void> _mudar(BuildContext context, {required bool amigo}) async {
    if (amigo) {
      final sim = await confirmar(
        context,
        titulo: 'Remover dos amigos?',
        texto: '$nome deixa de aparecer na tua lista, e tu na de $nome.',
        acao: 'Remover',
      );
      if (!sim) return;
    }
    String aviso;
    try {
      final api = ApiService();
      await (amigo ? api.removeAmigo(id) : api.addAmigo(id));
      aviso = amigo ? '$nome já não está nos teus amigos.' : '$nome está nos teus amigos.';
    } catch (e) {
      aviso = mensagemDeErro(e);
    }
    if (context.mounted) avisar(context, aviso);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Jogador')),
    body: Carregador(
      carregar: _carregar,
      construir:
          (context, dados) => ListView(
            padding: const EdgeInsets.all(margem),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              CabecalhoJogador(dados.jogador),
              const SizedBox(height: 16),
              Text('Nível ${dados.jogador.nivel}', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              SobreJogador(dados.jogador),
              const SizedBox(height: 24),
              if (dados.amigo)
                OutlinedButton.icon(
                  onPressed: () => _mudar(context, amigo: true),
                  icon: const Icon(Icons.person_remove_outlined),
                  label: const Text('Remover dos amigos'),
                )
              else
                FilledButton.icon(
                  onPressed: () => _mudar(context, amigo: false),
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('Adicionar amigo'),
                ),
            ],
          ),
    ),
  );
}
