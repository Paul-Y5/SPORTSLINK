import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/models/campo_priv.dart';
import 'package:sports_link/models/campo_pub.dart';
import 'package:sports_link/screens/campo_details.dart';
import 'package:sports_link/utils/formatos.dart';
import 'package:sports_link/widgets/estados.dart';

/// "Desde 20,00 €/h" for fields that are booked, "Acesso livre" for public ones.
String acessoDoCampo(Campo campo) => switch (campo) {
  CampoPriv(preco: final p?) => 'Desde ${preco(p)}/h',
  CampoPriv() => 'Sem horários definidos',
  _ => 'Acesso livre',
};

class CardCampo extends StatelessWidget {
  final Campo campo;
  final LatLng? perto;

  /// Replaces opening the field page, when the list is used to choose a field.
  final VoidCallback? onTap;

  const CardCampo({super.key, required this.campo, this.perto, this.onTap});

  @override
  Widget build(BuildContext context) {
    final campo = this.campo;
    final onde = [
      if (perto != null) distancia(campo.kmDe(perto!)),
      if (campo.endereco?.isNotEmpty ?? false)
        campo.endereco!
      else if (campo is CampoPub && campo.entidadePublicaResp.isNotEmpty)
        campo.entidadePublicaResp,
    ].join(' · ');
    return Card(
      child: InkWell(
        onTap:
            onTap ??
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CampoDetails(campo: campo)),
            ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(campo.nome, style: Theme.of(context).textTheme.titleMedium),
                    Detalhe(
                      campo is CampoPriv ? Icons.event_available : Icons.lock_open,
                      acessoDoCampo(campo),
                    ),
                    if (onde.isNotEmpty) Detalhe(Icons.place_outlined, onde),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
