import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/formulario.dart';
import 'package:sports_link/widgets/mapa.dart';

class EditarPerfilPage extends StatefulWidget {
  const EditarPerfilPage({super.key});

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  final _form = GlobalKey<FormularioState>();
  late final _user = context.read<UserProvider>().user!;
  late final _nome = TextEditingController(text: _user.nome);
  late final _descricao = TextEditingController(text: _user.descricao);
  late final _nacionalidade = TextEditingController(text: _user.nacionalidade);
  late final _telefone = TextEditingController(text: _user.numTele);
  late final _altura = TextEditingController(text: _texto(_user.altura));
  late final _peso = TextEditingController(text: _texto(_user.peso));
  bool _aEnviar = false;

  static String _texto(double? n) => n == null ? '' : '$n'.replaceAll('.', ',');

  @override
  void dispose() {
    for (final c in [_nome, _descricao, _nacionalidade, _telefone, _altura, _peso]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validar()) return;
    setState(() => _aEnviar = true);
    try {
      await context.read<UserProvider>().updateProfile(
        nome: _nome.text.trim(),
        descricao: _descricao.text.trim(),
        nacionalidade: _nacionalidade.text.trim(),
        numTele: _telefone.text.trim(),
        altura: numero(_altura.text),
        peso: numero(_peso.text),
      );
      if (!mounted) return;
      avisar(context, 'Perfil guardado.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _aEnviar = false);
      avisar(context, mensagemDeErro(e));
    }
  }

  static FormFieldValidator<String> _entre(double min, double max, String erro) => (texto) {
    if (texto == null || texto.trim().isEmpty) return null;
    final n = numero(texto);
    return n == null || n < min || n > max ? erro : null;
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Editar perfil')),
    body: Formulario(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(margem),
        children: [
          TextFormField(
            controller: _nome,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nome'),
            validator: (t) => (t ?? '').trim().length < 2 ? 'Indica o teu nome' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descricao,
            textCapitalization: TextCapitalization.sentences,
            minLines: 3,
            maxLines: 6,
            maxLength: 500,
            decoration: const InputDecoration(labelText: 'Sobre ti', alignLabelWithHint: true),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nacionalidade,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nacionalidade'),
          ),
          const SizedBox(height: 32),
          Text('Só para ti', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text('Os outros jogadores não veem estes dados.'),
          const SizedBox(height: 16),
          TextFormField(
            controller: _telefone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Telefone'),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _altura,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Altura (m)'),
                  validator: _entre(1, 2.5, 'Em metros, entre 1 e 2,5'),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _peso,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Peso (kg)'),
                  validator: _entre(20, 300, 'Em kg, entre 20 e 300'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    bottomNavigationBar: BarraDeAcao(
      child: FilledButton(onPressed: _aEnviar ? null : _guardar, child: const Text('Guardar')),
    ),
  );
}
