import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sports_link/models/reserva.dart';
import 'package:sports_link/services/api_service.dart';

/// The user's bookings, most recent day first, with the option to cancel.
class MinhasReservasPage extends StatefulWidget {
  const MinhasReservasPage({super.key});

  @override
  State<MinhasReservasPage> createState() => _MinhasReservasPageState();
}

class _MinhasReservasPageState extends State<MinhasReservasPage> {
  final ApiService _api = ApiService();
  List<Reserva>? _reservas;
  final Map<int, String> _campos = {};
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final reservas = [for (final json in await _api.getReservas()) Reserva.fromJson(json)];
      final porCarregar = {for (final r in reservas) r.campoId}.difference(_campos.keys.toSet());
      await Future.wait(porCarregar.map((id) async {
        _campos[id] = (await _api.getCampo(id))['nome'] as String;
      }));
      if (mounted) {
        setState(() {
          _reservas = reservas;
          _erro = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _erro = mensagemDeErro(e));
    }
  }

  Future<void> _cancelar(Reserva reserva) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar reserva?'),
        content: Text('${_campos[reserva.campoId]}, ${_quando(reserva)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Manter')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sim, cancelar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    try {
      await _api.cancelReserva(reserva.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagemDeErro(e))));
      }
    }
    await _carregar();
  }

  static String _quando(Reserva r) =>
      '${DateFormat('dd/MM/yyyy').format(r.data)}, ${r.horaInicio} às ${r.horaFim}';

  static bool _porComecar(Reserva r) =>
      DateTime.parse('${DateFormat('yyyy-MM-dd').format(r.data)} ${r.horaInicio}')
          .isAfter(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final reservas = _reservas;
    return Scaffold(
      appBar: AppBar(title: const Text('As minhas reservas')),
      body: _erro != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_erro!),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _carregar, child: const Text('Tentar de novo')),
                ],
              ),
            )
          : reservas == null
              ? const Center(child: CircularProgressIndicator(color: Colors.orange))
              : reservas.isEmpty
                  ? const Center(child: Text('Ainda não tens reservas.'))
                  : RefreshIndicator(
                      onRefresh: _carregar,
                      child: ListView(
                        padding: const EdgeInsets.all(12),
                        children: [for (final r in reservas) _buildReserva(r)],
                      ),
                    ),
    );
  }

  Widget _buildReserva(Reserva r) {
    final estado = toBeginningOfSentenceCase(r.estado.name);
    final total = r.totalPagamento == null ? '' : ' · ${r.totalPagamento!.toStringAsFixed(2)}€';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _campos[r.campoId] ?? '',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 4),
            Text(_quando(r)),
            Text('$estado$total'),
            if (r.canCancel && _porComecar(r))
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _cancelar(r),
                  child: const Text('Cancelar reserva', style: TextStyle(color: Colors.redAccent)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
