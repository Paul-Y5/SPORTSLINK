import 'package:flutter/material.dart';
import 'package:sports_link/models/reserva.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/services/reservas.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/estados.dart';

class CardReserva extends StatelessWidget {
  final ReservaComCampo dados;

  const CardReserva(this.dados, {super.key});

  Future<void> _cancelar(BuildContext context) async {
    final r = dados.reserva;
    final sim = await confirmar(
      context,
      titulo: 'Cancelar reserva?',
      texto: '${dados.campo}, ${quando(r.inicio)}',
      acao: 'Sim, cancelar',
      recusar: 'Manter',
    );
    if (!sim) return;
    String aviso;
    try {
      await ApiService().cancelReserva(r.id);
      aviso = 'Reserva cancelada.';
    } catch (e) {
      aviso = mensagemDeErro(e);
    }
    if (context.mounted) avisar(context, aviso);
  }

  @override
  Widget build(BuildContext context) {
    final r = dados.reserva;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${quando(r.inicio)} – ${r.horaFim}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Detalhe(Icons.place_outlined, dados.campo),
            if (r.totalPagamento != null)
              Detalhe(Icons.payments_outlined, preco(r.totalPagamento!)),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: r.podeCancelar ? 48 : 0),
              // The action goes to a second line when the text is large
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  switch (r.estado) {
                    EstadoReserva.pendente => const Estado(
                      Icons.hourglass_empty,
                      'Pendente',
                      Colors.orange,
                    ),
                    EstadoReserva.confirmada => const Estado(
                      Icons.check_circle_outline,
                      'Confirmada',
                      corBom,
                    ),
                    EstadoReserva.cancelada => const Estado(
                      Icons.cancel_outlined,
                      'Cancelada',
                      corNeutro,
                    ),
                  },
                  if (r.podeCancelar)
                    TextButton(
                      onPressed: () => _cancelar(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: const Text('Cancelar reserva'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
