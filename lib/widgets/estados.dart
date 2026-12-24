import 'package:flutter/material.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';

void avisar(BuildContext context, String texto) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));

/// Nothing to show yet, and what to do about it.
class EstadoVazio extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? texto;
  final Widget? acao;

  const EstadoVazio({super.key, required this.icone, required this.titulo, this.texto, this.acao});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 40, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(titulo, style: tema.textTheme.titleMedium, textAlign: TextAlign.center),
          if (texto != null) ...[
            const SizedBox(height: 8),
            Text(
              texto!,
              style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
          if (acao != null) ...[const SizedBox(height: 24), acao!],
        ],
      ),
    );
  }
}

class EstadoErro extends StatelessWidget {
  final String mensagem;
  final VoidCallback repetir;

  const EstadoErro({super.key, required this.mensagem, required this.repetir});

  @override
  Widget build(BuildContext context) => EstadoVazio(
    icone: Icons.cloud_off,
    titulo: mensagem,
    acao: FilledButton(onPressed: repetir, child: const Text('Tentar de novo')),
  );
}

/// Placeholder with the shape of a list of cards.
class ListaACarregar extends StatelessWidget {
  const ListaACarregar({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'A carregar',
    child: ListView.separated(
      padding: const EdgeInsets.all(margem),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const Card(child: SizedBox(height: 96)),
    ),
  );
}

/// Loads data and shows it, with the loading and error states, pull to refresh, and a silent
/// reload each time the user changes something on the server.
class Carregador<T> extends StatefulWidget {
  final Future<T> Function() carregar;
  final Widget Function(BuildContext context, T dados) construir;
  final Widget aCarregar;

  const Carregador({
    super.key,
    required this.carregar,
    required this.construir,
    this.aCarregar = const ListaACarregar(),
  });

  @override
  State<Carregador<T>> createState() => _CarregadorState<T>();
}

class _CarregadorState<T> extends State<Carregador<T>> {
  T? _dados;
  String? _erro;
  int _pedido = 0;

  @override
  void initState() {
    super.initState();
    ApiService.alteracoes.addListener(_carregar);
    _carregar();
  }

  @override
  void dispose() {
    ApiService.alteracoes.removeListener(_carregar);
    super.dispose();
  }

  Future<void> _carregar() async {
    final pedido = ++_pedido;
    if (_erro != null) setState(() => _erro = null);
    T? dados;
    String? erro;
    try {
      dados = await widget.carregar();
    } catch (e) {
      erro = mensagemDeErro(e);
    }
    // A newer request replaced this one
    if (!mounted || pedido != _pedido) return;
    if (erro != null && _dados != null) {
      avisar(context, erro);
      return;
    }
    setState(() {
      _dados = dados;
      _erro = erro;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dados = _dados;
    if (dados != null) {
      return RefreshIndicator(onRefresh: _carregar, child: widget.construir(context, dados));
    }
    if (_erro != null) return Center(child: EstadoErro(mensagem: _erro!, repetir: _carregar));
    return widget.aCarregar;
  }
}

/// A list that can be pulled to refresh even when it only has an empty state.
class ListaVazia extends StatelessWidget {
  final Widget child;

  const ListaVazia({super.key, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder:
        (context, limites) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: limites.maxHeight, minWidth: limites.maxWidth),
            child: Center(child: child),
          ),
        ),
  );
}

/// State of a booking or match: icon, word and colour.
class Estado extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Color cor;

  const Estado(this.icone, this.texto, this.cor, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icone, size: 16, color: cor),
      const SizedBox(width: 4),
      Text(texto, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cor)),
    ],
  );
}

/// Icon and text in one line, for the details of cards and pages.
class Detalhe extends StatelessWidget {
  final IconData icone;
  final String texto;

  const Detalhe(this.icone, this.texto, {super.key});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icone, size: 16, color: cor)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texto, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cor)),
          ),
        ],
      ),
    );
  }
}

/// How full something is, from 0 to 1.
class Medidor extends StatelessWidget {
  final double valor;
  final double altura;

  const Medidor(this.valor, {super.key, this.altura = 8});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: valor.clamp(0, 1),
      minHeight: altura,
      color: Theme.of(context).colorScheme.primary,
      backgroundColor: corMedidorVazio,
      borderRadius: BorderRadius.circular(altura / 2),
      // ignore: deprecated_member_use
      year2023: true,
    ),
  );
}

/// First letters of a name, for players without a photo.
class Avatar extends StatelessWidget {
  final String nome;
  final double raio;

  const Avatar(this.nome, {super.key, this.raio = 20});

  @override
  Widget build(BuildContext context) {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final letras =
        [
          if (partes.isNotEmpty) partes.first.characters.first,
          if (partes.length > 1) partes.last.characters.first,
        ].join().toUpperCase();
    final cores = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: raio,
        backgroundColor: cores.primaryContainer,
        child: Text(
          letras,
          style: TextStyle(
            color: cores.onPrimaryContainer,
            fontSize: raio * 0.75,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Asks before something that is hard to undo.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String acao,
  String recusar = 'Cancelar',
}) async =>
    await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(titulo),
            content: Text(texto),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(recusar)),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                child: Text(acao),
              ),
            ],
          ),
    ) ??
    false;
