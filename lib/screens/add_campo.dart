import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/formulario.dart';
import 'package:sports_link/widgets/mapa.dart';

/// Adds a public field. Closes with `true` once the server accepts it.
class AddCampo extends StatefulWidget {
  final LatLng? localInicial;

  const AddCampo({super.key, this.localInicial});

  @override
  State<AddCampo> createState() => _AddCampoState();
}

class _AddCampoState extends State<AddCampo> {
  final _form = GlobalKey<FormularioState>();
  final _nome = TextEditingController();
  final _endereco = TextEditingController();
  final _entidade = TextEditingController();
  final _descricao = TextEditingController();
  final _comprimento = TextEditingController();
  final _largura = TextEditingController();
  late LatLng? _local = widget.localInicial;
  bool _aEnviar = false;

  @override
  void dispose() {
    for (final c in [_nome, _endereco, _entidade, _descricao, _comprimento, _largura]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _marcar(FormFieldState<LatLng> campo) async {
    final escolhido = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                EscolherLocalPage(inicial: _local, utilizador: context.read<Localizacao>().posicao),
      ),
    );
    if (escolhido == null || !mounted) return;
    setState(() => _local = escolhido);
    campo.didChange(escolhido);
    campo.validate();
  }

  static String? _ouNada(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _adicionar() async {
    if (!_form.currentState!.validar()) return;
    setState(() => _aEnviar = true);
    try {
      await ApiService().createCampo(
        nome: _nome.text.trim(),
        latitude: _local!.latitude,
        longitude: _local!.longitude,
        endereco: _ouNada(_endereco),
        entidadeResponsavel: _ouNada(_entidade),
        descricao: _ouNada(_descricao),
        comprimento: numero(_comprimento.text),
        largura: numero(_largura.text),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _aEnviar = false);
      avisar(context, mensagemDeErro(e));
    }
  }

  static String? _medida(String? texto) {
    if (texto == null || texto.trim().isEmpty) return null;
    final n = numero(texto);
    return n == null || n <= 0 || n > 500 ? 'Em metros, até 500' : null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Novo campo público')),
    body: Formulario(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(margem),
        children: [
          TextFormField(
            controller: _nome,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nome'),
            validator: (t) => (t ?? '').trim().isEmpty ? 'Indica o nome do campo' : null,
          ),
          const SizedBox(height: 16),
          FormField<LatLng>(
            initialValue: _local,
            validator: (local) => local == null ? 'Marca o local no mapa' : null,
            builder:
                (campo) => InputDecorator(
                  decoration: InputDecoration(
                    errorText: campo.errorText,
                    contentPadding: EdgeInsets.zero,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: const Text('Local'),
                    subtitle: Text(_local == null ? 'Marcar no mapa' : 'Marcado no mapa'),
                    trailing: Icon(_local == null ? Icons.chevron_right : Icons.check),
                    onTap: () => _marcar(campo),
                  ),
                ),
          ),
          const SizedBox(height: 32),
          Text('Opcional', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          TextFormField(
            controller: _endereco,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Morada'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _entidade,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Entidade responsável',
              helperText: 'Por exemplo, a câmara municipal ou a junta de freguesia.',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descricao,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Descrição',
              helperText: 'Piso, iluminação, desportos, acessos.',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final (controlador, nome) in [
                (_comprimento, 'Comprimento (m)'),
                (_largura, 'Largura (m)'),
              ])
                Expanded(
                  child: TextFormField(
                    controller: controlador,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: nome),
                    validator: _medida,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
    bottomNavigationBar: BarraDeAcao(
      child: FilledButton(
        onPressed: _aEnviar ? null : _adicionar,
        child: const Text('Adicionar campo'),
      ),
    ),
  );
}
