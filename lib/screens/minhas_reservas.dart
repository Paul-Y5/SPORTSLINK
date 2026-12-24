import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/navegacao.dart';
import 'package:sports_link/models/reserva.dart';
import 'package:sports_link/services/reservas.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/widgets/card_reserva.dart';
import 'package:sports_link/widgets/estados.dart';

/// The user's bookings: the next ones first, then the past and cancelled.
class MinhasReservasPage extends StatelessWidget {
  const MinhasReservasPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reservas')),
    body: Carregador<List<ReservaComCampo>>(carregar: carregarReservas, construir: _construir),
  );

  Widget _construir(BuildContext context, List<ReservaComCampo> reservas) {
    final vazio = EstadoVazio(
      icone: Icons.event_outlined,
      titulo: 'Não tens reservas marcadas',
      texto: 'Escolhe um campo, vê as horas livres e reserva.',
      acao: FilledButton(
        onPressed: () => context.read<Navegacao>().abrir(context, Separador.campos),
        child: const Text('Procurar campos'),
      ),
    );
    if (reservas.isEmpty) return ListaVazia(child: vazio);
    final agora = DateTime.now();
    bool ativa(ReservaComCampo r) =>
        r.reserva.estado != EstadoReserva.cancelada && r.reserva.fim.isAfter(agora);
    final proximas =
        reservas.where(ativa).toList()
          ..sort((a, b) => a.reserva.inicio.compareTo(b.reserva.inicio));
    final outras =
        reservas.where((r) => !ativa(r)).toList()
          ..sort((a, b) => b.reserva.inicio.compareTo(a.reserva.inicio));
    return ListView(
      padding: const EdgeInsets.all(margem),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (proximas.isEmpty) vazio,
        for (final r in proximas)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: CardReserva(r)),
        if (outras.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('Anteriores e canceladas', style: Theme.of(context).textTheme.titleMedium),
          ),
        for (final r in outras)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: CardReserva(r)),
      ],
    );
  }
}
