import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/navegacao.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/utils/horarios.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/mapa.dart';
import 'package:table_calendar/table_calendar.dart';

/// Books a private field: day, start time and duration on one screen.
class PageReserva extends StatefulWidget {
  final CampoPriv campo;

  const PageReserva({super.key, required this.campo});

  @override
  State<PageReserva> createState() => _PageReservaState();
}

class _PageReservaState extends State<PageReserva> {
  static const _diasMostrados = 90;

  final ApiService _api = ApiService();
  final DateTime _hoje = DateUtils.dateOnly(DateTime.now());

  late DateTime _dia = _hoje;
  late DateTime _mesVisivel = _hoje;
  VagaInicio? _vaga;
  int _horas = 1;

  /// Booked (start, end) by day; null until loaded.
  Map<DateTime, List<(String, String)>>? _ocupadas;
  String? _erro;
  bool _aEnviar = false;
  final _duracao = GlobalKey();

  @override
  void initState() {
    super.initState();
    _carregarOcupacao();
  }

  Future<void> _carregarOcupacao() async {
    if (_erro != null) setState(() => _erro = null);
    try {
      final dados = await _api.getOcupacao(
        widget.campo.id,
        _iso(_hoje),
        _iso(DateUtils.addDaysToDate(_hoje, _diasMostrados)),
      );
      final primeira = _ocupadas == null;
      final ocupadas = <DateTime, List<(String, String)>>{};
      for (final o in dados) {
        ocupadas.putIfAbsent(DateTime.parse(o['data']), () => []).add((
          o['hora_inicio'] as String,
          o['hora_fim'] as String,
        ));
      }
      if (!mounted) return;
      setState(() {
        _ocupadas = ocupadas;
        if (primeira) _dia = _mesVisivel = _primeiroDiaLivre();
      });
    } catch (e) {
      if (mounted) setState(() => _erro = mensagemDeErro(e));
    }
  }

  DateTime _primeiroDiaLivre() {
    for (var i = 0; i <= _diasMostrados; i++) {
      final d = DateUtils.addDaysToDate(_hoje, i);
      if (_vagas(d).isNotEmpty) return d;
    }
    return _hoje;
  }

  static String _iso(DateTime dia) => DateFormat('yyyy-MM-dd').format(dia);

  List<VagaInicio> _vagas(DateTime d) => vagasDoDia(
    widget.campo.horariosDoDia(d),
    _ocupadas?[d] ?? [],
    depoisDe: DateUtils.isSameDay(d, _hoje) ? hora(DateTime.now()) : null,
  );

  int _horasAbertas(DateTime d) => widget.campo
      .horariosDoDia(d)
      .fold(0, (n, h) => n + (paraMinutos(h.fecho) - paraMinutos(h.abertura)) ~/ 60);

  Future<void> _confirmar() async {
    final vaga = _vaga!;
    setState(() => _aEnviar = true);
    try {
      await _api.createReserva(
        campoId: widget.campo.id,
        data: _iso(_dia),
        horaInicio: vaga.inicio,
        horaFim: vaga.fim(_horas),
      );
      if (!mounted) return;
      avisar(context, 'Reserva feita.');
      context.read<Navegacao>().abrir(context, Separador.reservas);
    } catch (e) {
      if (!mounted) return;
      avisar(context, mensagemDeErro(e));
      setState(() {
        _aEnviar = false;
        _vaga = null;
      });
      // Someone may have taken the slot in the meantime
      await _carregarOcupacao();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vaga = _vaga;
    return Scaffold(
      appBar: AppBar(title: Text(widget.campo.nome)),
      body:
          _erro != null
              ? Center(child: EstadoErro(mensagem: _erro!, repetir: _carregarOcupacao))
              : _ocupadas == null
              ? const ListaACarregar()
              : ListView(
                padding: const EdgeInsets.all(margem),
                children: [
                  _buildCalendar(),
                  const SizedBox(height: 8),
                  const _Legenda(),
                  const SizedBox(height: 24),
                  ..._buildHoras(vaga),
                ],
              ),
      bottomNavigationBar:
          vaga == null
              ? null
              : BarraDeAcao(
                texto:
                    '${dia(_dia)}, ${vaga.inicio} – ${vaga.fim(_horas)} · '
                    '${preco(vaga.precoPorHora * _horas)}\n'
                    'A reserva fica pendente: ainda não é possível pagar na app.',
                child: FilledButton(
                  onPressed: _aEnviar ? null : _confirmar,
                  child: const Text('Reservar'),
                ),
              ),
    );
  }

  /// The bar with the total covers the end of the list on small phones.
  void _mostrarDuracao() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final contexto = _duracao.currentContext;
    if (contexto == null) return;
    Scrollable.ensureVisible(
      contexto,
      alignment: 0.5,
      duration:
          MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
    );
  });

  List<Widget> _buildHoras(VagaInicio? vaga) {
    final texto = Theme.of(context).textTheme;
    final vagas = _vagas(_dia);
    if (vagas.isEmpty) {
      return [
        Text(
          widget.campo.horariosDoDia(_dia).isEmpty
              ? 'O campo está fechado neste dia.'
              : 'Já não há horas livres neste dia.',
          style: texto.bodyLarge,
        ),
      ];
    }
    return [
      Text('Início', style: texto.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final v in vagas)
            _chip(v.inicio, v.inicio == vaga?.inicio, () {
              _vaga = v;
              _horas = _horas.clamp(1, v.maxHoras);
              _mostrarDuracao();
            }),
        ],
      ),
      if (vaga != null) ...[
        const SizedBox(height: 16),
        Text('Duração', key: _duracao, style: texto.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var h = 1; h <= vaga.maxHoras; h++)
              _chip(duracao(h * 60), h == _horas, () => _horas = h),
          ],
        ),
      ],
    ];
  }

  Widget _chip(String texto, bool escolhido, VoidCallback escolher) => ChoiceChip(
    label: Text(texto),
    labelStyle: TextStyle(color: escolhido ? Colors.black : null),
    showCheckmark: false,
    selected: escolhido,
    onSelected: (_) => setState(escolher),
  );

  Widget _buildCalendar() {
    final letra = MediaQuery.textScalerOf(context);
    final cores = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TableCalendar(
          locale: 'pt_PT',
          firstDay: _hoje,
          lastDay: DateUtils.addDaysToDate(_hoje, _diasMostrados),
          focusedDay: _mesVisivel,
          startingDayOfWeek: StartingDayOfWeek.monday,
          availableGestures: AvailableGestures.horizontalSwipe,
          headerStyle: HeaderStyle(
            titleCentered: true,
            titleTextFormatter:
                (mes, _) => toBeginningOfSentenceCase(DateFormat('MMMM y', 'pt_PT').format(mes)),
            titleTextStyle: Theme.of(context).textTheme.titleMedium!,
            formatButtonVisible: false,
            leftChevronIcon: const Icon(Icons.chevron_left, semanticLabel: 'Mês anterior'),
            rightChevronIcon: const Icon(Icons.chevron_right, semanticLabel: 'Mês seguinte'),
          ),
          daysOfWeekHeight: letra.scale(24),
          daysOfWeekStyle: DaysOfWeekStyle(
            dowTextFormatter: (dia, _) => DateFormat.E('pt_PT').format(dia).substring(0, 3),
            weekdayStyle: TextStyle(color: cores.onSurfaceVariant),
            weekendStyle: TextStyle(color: cores.onSurfaceVariant),
          ),
          rowHeight: letra.scale(20) + 32,
          selectedDayPredicate: (day) => isSameDay(_dia, day),
          onPageChanged: (mes) => _mesVisivel = mes,
          onDaySelected:
              (dia, mes) => setState(() {
                _dia = DateUtils.dateOnly(dia);
                _mesVisivel = mes;
                _vaga = null;
              }),
          calendarBuilders: CalendarBuilders(
            prioritizedBuilder: (context, dia, _) => _buildDia(DateUtils.dateOnly(dia)),
            // The calendar reads out each date and hides what is in the cell from screen readers
            markerBuilder:
                (context, dia, _) => Positioned.fill(child: _leituraDoDia(DateUtils.dateOnly(dia))),
          ),
        ),
      ),
    );
  }

  ({int livres, int abertas}) _ocupacaoDoDia(DateTime d) {
    final abertas = d.isBefore(_hoje) ? 0 : _horasAbertas(d);
    return (livres: abertas == 0 ? 0 : _vagas(d).length, abertas: abertas);
  }

  Widget _leituraDoDia(DateTime d) {
    final (:livres, :abertas) = _ocupacaoDoDia(d);
    return Semantics(
      button: true,
      selected: isSameDay(d, _dia),
      label: abertas == 0 ? 'fechado' : '$livres de $abertas horas livres',
    );
  }

  /// Day number over a meter of the hours still free. Closed and past days have no meter.
  Widget _buildDia(DateTime d) {
    final cores = Theme.of(context).colorScheme;
    final (:livres, :abertas) = _ocupacaoDoDia(d);
    final escolhido = isSameDay(d, _dia);
    return Container(
      key: ValueKey('dia-${_iso(d)}'),
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: escolhido ? Border.all(color: cores.onSurface, width: 2) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${d.day}',
                style: TextStyle(
                  color: livres == 0 ? cores.outline : cores.onSurface,
                  fontWeight: escolhido ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          if (abertas == 0) const SizedBox(height: 4) else Medidor(livres / abertas, altura: 4),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda();

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodySmall;
    Widget item(double valor, String texto) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 24, child: Medidor(valor, altura: 4)),
        const SizedBox(width: 6),
        Text(texto, style: estilo),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        item(1, 'tudo livre'),
        item(0.5, 'metade livre'),
        item(0, 'sem horas'),
        Text('sem barra: fechado', style: estilo),
      ],
    );
  }
}
