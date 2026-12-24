import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/controller_dropdown.dart' as dpd;
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/carouselbg.dart';
import 'package:sports_link/styles/custom_appbar.dart';
import 'package:sports_link/utils/horarios.dart';
import 'package:sports_link/widgets/style_row.dart';
import 'package:table_calendar/table_calendar.dart';

/// Books a private field. Closes with `true` once the server accepts the booking.
class PageReserva extends StatefulWidget {
  final CampoPriv campo;

  const PageReserva({super.key, required this.campo});

  @override
  PageReservaState createState() => PageReservaState();
}

class PageReservaState extends State<PageReserva> {
  static const _diasMostrados = 90;

  final ApiService _api = ApiService();
  final GlobalKey notificationButtonKey = GlobalKey();

  late DateTime _dia = DateUtils.dateOnly(DateTime.now());
  late DateTime _mesVisivel = _dia;
  VagaInicio? _vaga;
  int _horas = 1;

  /// Booked (start, end) by day; null until loaded.
  Map<DateTime, List<(String, String)>>? _ocupadas;
  String? _erro;
  bool _aEnviar = false;

  @override
  void initState() {
    super.initState();
    _carregarOcupacao();
  }

  Future<void> _carregarOcupacao() async {
    final hoje = DateUtils.dateOnly(DateTime.now());
    try {
      final dados = await _api.getOcupacao(
        widget.campo.id,
        _iso(hoje),
        _iso(DateUtils.addDaysToDate(hoje, _diasMostrados)),
      );
      final ocupadas = <DateTime, List<(String, String)>>{};
      for (final o in dados) {
        ocupadas
            .putIfAbsent(DateTime.parse(o['data']), () => [])
            .add((o['hora_inicio'] as String, o['hora_fim'] as String));
      }
      if (mounted) {
        setState(() {
          _ocupadas = ocupadas;
          _erro = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _erro = mensagemDeErro(e));
    }
  }

  static String _iso(DateTime dia) => DateFormat('yyyy-MM-dd').format(dia);

  List<VagaInicio> _vagas(DateTime dia) {
    final d = DateUtils.dateOnly(dia);
    final agora = DateTime.now();
    return vagasDoDia(
      widget.campo.horariosDoDia(d),
      _ocupadas?[d] ?? [],
      depoisDe: DateUtils.isSameDay(d, agora) ? DateFormat('HH:mm').format(agora) : null,
    );
  }

  void _avisar(String texto) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));

  Future<T?> _escolher<T>(String titulo, Map<T, String> opcoes) => showDialog<T>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(titulo),
          children: [
            for (final opcao in opcoes.entries)
              SimpleDialogOption(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                onPressed: () => Navigator.pop(context, opcao.key),
                child: Text(opcao.value),
              ),
          ],
        ),
      );

  Future<void> _escolherHorario() async {
    final vagas = _vagas(_dia);
    if (vagas.isEmpty) {
      _avisar('Não há horários disponíveis para este dia.');
      return;
    }
    final vaga = await _escolher('Hora de início', {for (final v in vagas) v: v.inicio});
    if (vaga == null || !mounted) return;
    final horas = await _escolher('Duração', {
      for (var h = 1; h <= vaga.maxHoras; h++)
        h: '${h}h (${vaga.inicio} – ${vaga.fim(h)}): '
            '${(vaga.precoPorHora * h).toStringAsFixed(2)}€',
    });
    if (horas == null || !mounted) return;
    setState(() {
      _vaga = vaga;
      _horas = horas;
    });
  }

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
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _avisar(mensagemDeErro(e));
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
    final user = context.watch<UserProvider>().user;
    final vaga = _vaga;
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Stack(
          children: [
            const Carouselbg(),
            Scaffold(
              backgroundColor: Colors.transparent,
              appBar: CustomAppBar(
                notificationButtonKey: notificationButtonKey,
                onNotificationPressed: (context) {
                  if (user != null) {
                    dpd.showNotificationDropdown(context, notificationButtonKey, user);
                  }
                },
                onMenuPressed: dpd.toggleDropdownOverlay,
              ),
              body: _ocupadas == null
                  ? Center(
                      child: _erro == null
                          ? const CircularProgressIndicator(color: Colors.orange)
                          : _buildErro(),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            widget.campo.nome,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCalendar(),
                          const SizedBox(height: 10),
                          _buildLegenda(),
                          const SizedBox(height: 20),
                          if (vaga != null) _buildResumo(vaga),
                          ElevatedButton(
                            onPressed: _escolherHorario,
                            child: Text(vaga == null ? 'Escolher horário' : 'Mudar horário'),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: vaga == null || _aEnviar ? null : _confirmar,
                            child: const Text('Confirmar Reserva'),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErro() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_erro!, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _carregarOcupacao, child: const Text('Tentar de novo')),
        ],
      );

  Widget _buildResumo(VagaInicio vaga) => Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              buildInfoRow('Data', DateFormat('dd/MM/yyyy').format(_dia)),
              const SizedBox(height: 8),
              buildInfoRow('Horário', '${vaga.inicio} às ${vaga.fim(_horas)}'),
              const SizedBox(height: 8),
              buildInfoRow('Total', '${(vaga.precoPorHora * _horas).toStringAsFixed(2)}€'),
              const SizedBox(height: 8),
              const Text(
                'O pagamento na app ainda não está disponível. A reserva fica pendente.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      );

  Widget _buildCalendar() {
    final hoje = DateUtils.dateOnly(DateTime.now());
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromARGB(165, 255, 255, 255),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TableCalendar(
        locale: 'pt_PT',
        firstDay: hoje,
        lastDay: DateUtils.addDaysToDate(hoje, _diasMostrados),
        focusedDay: _mesVisivel,
        startingDayOfWeek: StartingDayOfWeek.monday,
        availableGestures: AvailableGestures.horizontalSwipe,
        headerStyle: const HeaderStyle(
          titleCentered: true,
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
          formatButtonVisible: false,
          leftChevronIcon: Icon(Icons.chevron_left, color: Colors.orange),
          rightChevronIcon: Icon(Icons.chevron_right, color: Colors.orange),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          dowTextFormatter: (dia, _) => DateFormat.E('pt_PT').format(dia).substring(0, 3),
          weekdayStyle: const TextStyle(color: Colors.black87),
          weekendStyle: const TextStyle(color: Colors.black87),
        ),
        selectedDayPredicate: (day) => isSameDay(_dia, day),
        onPageChanged: (mes) => _mesVisivel = mes,
        onDaySelected: (dia, mes) => setState(() {
          _dia = DateUtils.dateOnly(dia);
          _mesVisivel = mes;
          _vaga = null;
        }),
        calendarBuilders: CalendarBuilders(
          prioritizedBuilder: (context, dia, _) => _buildDia(dia),
        ),
      ),
    );
  }

  Widget _buildDia(DateTime dia) {
    final d = DateUtils.dateOnly(dia);
    final passado = d.isBefore(DateUtils.dateOnly(DateTime.now()));
    final cor = passado || widget.campo.horariosDoDia(d).isEmpty
        ? null // closed
        : _vagas(d).isEmpty
            ? Colors.red
            : (_ocupadas?[d] ?? []).isNotEmpty
                ? Colors.orange
                : Colors.green;
    return Container(
      key: ValueKey('dia-${_iso(d)}'),
      margin: const EdgeInsets.all(6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(10),
        border: isSameDay(d, _dia) ? Border.all(color: Colors.black, width: 3) : null,
      ),
      child: Text(
        '${dia.day}',
        style: TextStyle(color: cor == null ? Colors.black45 : Colors.black),
      ),
    );
  }

  Widget _buildLegenda() {
    Widget item(Color color, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 16, height: 16, color: color),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Colors.white)),
          ],
        );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 4,
      children: [
        item(Colors.green, 'Livre'),
        item(Colors.orange, 'Com reservas'),
        item(Colors.red, 'Sem vagas'),
      ],
    );
  }
}
