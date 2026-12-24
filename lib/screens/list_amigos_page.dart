import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/models/jogador.dart';
import 'package:sports_link/screens/jogador_page.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/widgets/estados.dart';

class ListAmigosPage extends StatelessWidget {
  const ListAmigosPage({super.key});

  Future<void> _adicionar(BuildContext context) async {
    final nome = await showDialog<String>(
      context: context,
      builder: (_) => const _AdicionarAmigo(),
    );
    if (nome != null && context.mounted) avisar(context, '$nome está nos teus amigos.');
  }

  @override
  Widget build(BuildContext context) {
    final codigo = context.watch<UserProvider>().user?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Amigos'),
        actions: [
          IconButton(
            tooltip: 'Adicionar amigo',
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => _adicionar(context),
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            title: Text('O teu código: $codigo'),
            subtitle: const Text('Dá-o a quem te quiser adicionar.'),
            trailing: IconButton(
              tooltip: 'Copiar o código',
              icon: const Icon(Icons.copy),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: '$codigo'));
                if (context.mounted) avisar(context, 'Código copiado.');
              },
            ),
          ),
          const Divider(),
          Expanded(
            child: Carregador<List<Jogador>>(
              carregar:
                  () async =>
                      [for (final json in await ApiService().getAmigos()) Jogador.fromJson(json)]
                        ..sort((a, b) => a.nome.compareTo(b.nome)),
              construir: _construir,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construir(BuildContext context, List<Jogador> amigos) {
    if (amigos.isEmpty) {
      return ListaVazia(
        child: EstadoVazio(
          icone: Icons.group_outlined,
          titulo: 'Ainda não tens amigos na lista',
          texto: 'Pede o código a alguém, ou abre o perfil de quem jogou contigo numa partida.',
          acao: FilledButton(
            onPressed: () => _adicionar(context),
            child: const Text('Adicionar com código'),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: margem / 2),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        for (final a in amigos)
          ListTile(
            leading: Avatar(a.nome),
            title: Text(a.nome),
            subtitle: a.nacionalidade == null ? null : Text(a.nacionalidade!),
            trailing: const Icon(Icons.chevron_right),
            onTap:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => JogadorPage(id: a.id, nome: a.nome)),
                ),
          ),
      ],
    );
  }
}

/// Closes with the name of the player who was added.
class _AdicionarAmigo extends StatefulWidget {
  const _AdicionarAmigo();

  @override
  State<_AdicionarAmigo> createState() => _AdicionarAmigoState();
}

class _AdicionarAmigoState extends State<_AdicionarAmigo> {
  final _codigo = TextEditingController();
  String? _erro;
  bool _aEnviar = false;

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _adicionar() async {
    final codigo = int.tryParse(_codigo.text);
    if (codigo == null) {
      setState(() => _erro = 'Escreve o código, que é um número');
      return;
    }
    setState(() {
      _aEnviar = true;
      _erro = null;
    });
    try {
      final amigo = await ApiService().addAmigo(codigo);
      if (mounted) Navigator.pop(context, amigo['nome'] as String);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = mensagemDeErro(e);
        _aEnviar = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Adicionar amigo'),
    content: TextField(
      controller: _codigo,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onSubmitted: (_) => _adicionar(),
      decoration: InputDecoration(
        labelText: 'Código do amigo',
        helperText: 'Aparece na lista de amigos de cada jogador.',
        errorText: _erro,
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      TextButton(onPressed: _aEnviar ? null : _adicionar, child: const Text('Adicionar')),
    ],
  );
}
