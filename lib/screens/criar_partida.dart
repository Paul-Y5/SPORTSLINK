import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/navegacao.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/partida.dart';
import 'package:sports_link/screens/partida_page.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/mapa.dart';

/// Creates a match on a public field.
class CriarPartidaPage extends StatefulWidget {
  final Campo campo;
  final DateTime? inicioProposto;

  const CriarPartidaPage({super.key, required this.campo, this.inicioProposto});

  @override
  State<CriarPartidaPage> createState() => _CriarPartidaPageState();
}

class _CriarPartidaPageState extends State<CriarPartidaPage> {
  static const _minimo = 2, _maximo = 50;

  late DateTime _inicio = widget.inicioProposto ?? _amanhaAs18();
  int _duracao = 60;
  int _lugares = 10;
  bool _aEnviar = false;

  static DateTime _amanhaAs18() {
    final hoje = DateTime.now();
    return DateTime(hoje.year, hoje.month, hoje.day + 1, 18);
  }

  Future<void> _escolherDia() async {
    final hoje = DateUtils.dateOnly(DateTime.now());
    final escolhido = await showDatePicker(
      context: context,
      initialDate: _inicio,
      firstDate: hoje,
      lastDate: DateUtils.addMonthsToMonthDate(hoje, 13),
    );
    if (escolhido == null) return;
    setState(
      () =>
          _inicio = DateTime(
            escolhido.year,
            escolhido.month,
            escolhido.day,
            _inicio.hour,
            _inicio.minute,
          ),
    );
  }

  Future<void> _escolherHora() async {
    final escolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_inicio),
    );
    if (escolhida == null) return;
    setState(
      () =>
          _inicio = DateTime(
            _inicio.year,
            _inicio.month,
            _inicio.day,
            escolhida.hour,
            escolhida.minute,
          ),
    );
  }

  Future<void> _criar() async {
    if (!_inicio.isAfter(DateTime.now())) {
      avisar(context, 'Essa hora já passou. Escolhe outra.');
      return;
    }
    setState(() => _aEnviar = true);
    try {
      final partida = Partida.fromJson(
        await ApiService().createPartida(
          campoId: widget.campo.id,
          dataHora: _inicio.toIso8601String(),
          duracao: _duracao,
          maxJogadores: _lugares,
        ),
      );
      if (!mounted) return;
      avisar(context, 'Partida criada. Os outros jogadores já a podem ver.');
      context.read<Navegacao>().abrir(context, Separador.partidas);
      Navigator.push(context, MaterialPageRoute(builder: (_) => PartidaPage(partida: partida)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _aEnviar = false);
      avisar(context, mensagemDeErro(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Criar partida')),
      body: ListView(
        padding: const EdgeInsets.all(margem),
        children: [
          Text(widget.campo.nome, style: texto.headlineSmall),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Dia'),
                  subtitle: Text(dia(_inicio)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: _escolherDia,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Hora de início'),
                  subtitle: Text(hora(_inicio)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: _escolherHora,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Duração', style: texto.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final minutos in const [60, 90, 120, 180])
                ChoiceChip(
                  label: Text(duracao(minutos)),
                  labelStyle: TextStyle(color: _duracao == minutos ? Colors.black : null),
                  selected: _duracao == minutos,
                  onSelected: (_) => setState(() => _duracao = minutos),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Jogadores, contando contigo', style: texto.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton.outlined(
                tooltip: 'Menos um lugar',
                onPressed: _lugares > _minimo ? () => setState(() => _lugares--) : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 72,
                child: Text('$_lugares', style: texto.headlineSmall, textAlign: TextAlign.center),
              ),
              IconButton.outlined(
                tooltip: 'Mais um lugar',
                onPressed: _lugares < _maximo ? () => setState(() => _lugares++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BarraDeAcao(
        child: FilledButton(
          onPressed: _aEnviar ? null : _criar,
          child: const Text('Criar partida'),
        ),
      ),
    );
  }
}
