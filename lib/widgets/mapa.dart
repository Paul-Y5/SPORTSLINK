import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sports_link/styles/tema.dart';

/// OpenStreetMap with the credit its licence asks for.
class Mapa extends StatelessWidget {
  final MapOptions opcoes;
  final List<Widget> camadas;

  const Mapa({super.key, required this.opcoes, this.camadas = const []});

  /// Whole of mainland Portugal, for when there is nothing better to centre on.
  static const portugal = LatLng(39.6, -8.0);

  @override
  Widget build(BuildContext context) => FlutterMap(
    options: opcoes,
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.example.sports_link',
        tileProvider: NetworkTileProvider(silenceExceptions: true),
      ),
      ...camadas,
      Align(
        alignment: Alignment.bottomRight,
        child: Container(
          color: Colors.black87,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: const Text(
            '© OpenStreetMap contributors',
            style: TextStyle(fontSize: 11, color: Colors.white),
          ),
        ),
      ),
    ],
  );
}

Marker marcadorCampo(LatLng local, {String? nome, VoidCallback? onTap}) => Marker(
  point: local,
  width: 48,
  height: 48,
  alignment: Alignment.topCenter,
  child: Semantics(
    button: onTap != null,
    label: nome,
    child: GestureDetector(
      onTap: onTap,
      child: const Icon(
        Icons.location_pin,
        size: 44,
        color: Colors.orange,
        shadows: [Shadow(blurRadius: 6)],
      ),
    ),
  ),
);

Marker marcadorUtilizador(LatLng local) => Marker(
  point: local,
  width: 24,
  height: 24,
  child: Semantics(
    label: 'A tua localização',
    child: Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
    ),
  ),
);

/// Where one place is, on a screen of its own.
class MapaDoCampoPage extends StatelessWidget {
  final String nome;
  final LatLng local;
  final LatLng? utilizador;

  const MapaDoCampoPage({super.key, required this.nome, required this.local, this.utilizador});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(nome)),
    body: Mapa(
      opcoes: MapOptions(initialCenter: local, initialZoom: 15, maxZoom: 19),
      camadas: [
        MarkerLayer(
          markers: [
            if (utilizador != null) marcadorUtilizador(utilizador!),
            marcadorCampo(local, nome: nome),
          ],
        ),
      ],
    ),
  );
}

/// Small still map that opens the full one.
class MiniMapa extends StatelessWidget {
  final String nome;
  final LatLng local;
  final LatLng? utilizador;

  const MiniMapa({super.key, required this.nome, required this.local, this.utilizador});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Ver $nome no mapa',
    excludeSemantics: true,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 160,
        child: Stack(
          children: [
            ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: IgnorePointer(
                child: Mapa(
                  opcoes: MapOptions(
                    initialCenter: local,
                    initialZoom: 14,
                    interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                  ),
                  camadas: [
                    MarkerLayer(markers: [marcadorCampo(local)]),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  MapaDoCampoPage(nome: nome, local: local, utilizador: utilizador),
                        ),
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Lets the user mark a place. Closes with the chosen position.
class EscolherLocalPage extends StatefulWidget {
  final LatLng? inicial;
  final LatLng? utilizador;

  const EscolherLocalPage({super.key, this.inicial, this.utilizador});

  @override
  State<EscolherLocalPage> createState() => _EscolherLocalPageState();
}

class _EscolherLocalPageState extends State<EscolherLocalPage> {
  late LatLng? _local = widget.inicial;

  @override
  Widget build(BuildContext context) {
    final centro = widget.inicial ?? widget.utilizador;
    return Scaffold(
      appBar: AppBar(title: const Text('Marcar o local')),
      body: Column(
        children: [
          Expanded(
            child: Mapa(
              opcoes: MapOptions(
                initialCenter: centro ?? Mapa.portugal,
                initialZoom: centro == null ? 7 : 16,
                maxZoom: 19,
                onTap: (_, ponto) => setState(() => _local = ponto),
              ),
              camadas: [
                MarkerLayer(
                  markers: [
                    if (widget.utilizador != null) marcadorUtilizador(widget.utilizador!),
                    if (_local != null) marcadorCampo(_local!, nome: 'Local escolhido'),
                  ],
                ),
              ],
            ),
          ),
          BarraDeAcao(
            texto: _local == null ? 'Aproxima o mapa e toca no local do campo.' : null,
            child: FilledButton(
              onPressed: _local == null ? null : () => Navigator.pop(context, _local),
              child: const Text('Usar este local'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar fixed at the bottom of a screen with its main action.
class BarraDeAcao extends StatelessWidget {
  final String? texto;
  final Widget child;

  const BarraDeAcao({super.key, this.texto, required this.child});

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(margem),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (texto != null) ...[
              Text(texto!, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    ),
  );
}
