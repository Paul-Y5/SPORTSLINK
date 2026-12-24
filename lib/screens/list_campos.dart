import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/models/campo.dart';
import 'package:sports_link/screens/add_campo.dart';
import 'package:sports_link/screens/campo_details.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/widgets/card_campo.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/mapa.dart';

/// Every field, or only the public ones, going through all the pages of the API.
Future<List<Campo>> carregarCampos({String? tipo}) async {
  const porPagina = 50;
  final campos = <Campo>[];
  for (var pagina = 1; ; pagina++) {
    final r = await ApiService().getCampos(tipo: tipo, page: pagina, perPage: porPagina);
    final lidos = [for (final json in r['campos']) Campo.fromJson(json)];
    campos.addAll(lidos);
    if (lidos.length < porPagina) return campos;
  }
}

/// List and map of fields. With [escolher] it is used to pick a public field for a match and
/// closes with it.
class ListCampos extends StatefulWidget {
  final bool escolher;

  const ListCampos({super.key, this.escolher = false});

  @override
  State<ListCampos> createState() => _ListCamposState();
}

class _ListCamposState extends State<ListCampos> {
  final _pesquisa = TextEditingController();
  TipoCampo _tipo = TipoCampo.todos;
  bool _noMapa = false;

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  Future<void> _adicionar() async {
    final criado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddCampo()),
    );
    if (criado == true && mounted) avisar(context, 'Campo adicionado.');
  }

  void _abrir(Campo campo) =>
      widget.escolher
          ? Navigator.pop(context, campo)
          : Navigator.push(context, MaterialPageRoute(builder: (_) => CampoDetails(campo: campo)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.escolher ? 'Escolher campo' : 'Campos'),
        actions: [
          IconButton(
            tooltip: _noMapa ? 'Ver em lista' : 'Ver no mapa',
            icon: Icon(_noMapa ? Icons.view_list : Icons.map_outlined),
            onPressed: () => setState(() => _noMapa = !_noMapa),
          ),
          IconButton(
            tooltip: 'Adicionar campo público',
            icon: const Icon(Icons.add_location_alt_outlined),
            onPressed: _adicionar,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(margem, 4, margem, 8),
            child: TextField(
              controller: _pesquisa,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Procurar por nome ou morada',
                prefixIcon: const Icon(Icons.search),
                suffixIcon:
                    _pesquisa.text.isEmpty
                        ? null
                        : IconButton(
                          tooltip: 'Limpar',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(_pesquisa.clear),
                        ),
              ),
            ),
          ),
          if (!widget.escolher)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: margem),
              child: Row(
                spacing: 8,
                children: [
                  for (final (tipo, nome) in const [
                    (TipoCampo.todos, 'Todos'),
                    (TipoCampo.privado, 'Com reserva'),
                    (TipoCampo.publico, 'Públicos'),
                  ])
                    ChoiceChip(
                      label: Text(nome),
                      labelStyle: TextStyle(color: _tipo == tipo ? Colors.black : null),
                      selected: _tipo == tipo,
                      onSelected: (_) => setState(() => _tipo = tipo),
                    ),
                ],
              ),
            ),
          Expanded(
            child: Carregador<List<Campo>>(
              carregar: () => carregarCampos(tipo: widget.escolher ? 'publico' : null),
              construir: _construir,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construir(BuildContext context, List<Campo> todos) {
    final perto = context.watch<Localizacao>().posicao;
    final campos = filtrarCampos(todos, pesquisa: _pesquisa.text, tipo: _tipo, perto: perto);
    if (campos.isEmpty) {
      return ListaVazia(
        child:
            todos.isEmpty
                ? EstadoVazio(
                  icone: Icons.place_outlined,
                  titulo: 'Ainda não há campos',
                  texto: 'Conheces um campo público? Adiciona-o para os outros o encontrarem.',
                  acao: FilledButton(
                    onPressed: _adicionar,
                    child: const Text('Adicionar campo público'),
                  ),
                )
                : EstadoVazio(
                  icone: Icons.search_off,
                  titulo: 'Nenhum campo encontrado',
                  texto: 'Experimenta outro nome ou mostra todos os tipos de campo.',
                  acao: OutlinedButton(
                    onPressed:
                        () => setState(() {
                          _pesquisa.clear();
                          _tipo = TipoCampo.todos;
                        }),
                    child: const Text('Limpar a pesquisa'),
                  ),
                ),
      );
    }
    if (_noMapa) return _MapaDosCampos(campos: campos, perto: perto, abrir: _abrir);
    return ListView.separated(
      padding: const EdgeInsets.all(margem),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: campos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder:
          (_, i) => CardCampo(campo: campos[i], perto: perto, onTap: () => _abrir(campos[i])),
    );
  }
}

class _MapaDosCampos extends StatefulWidget {
  final List<Campo> campos;
  final LatLng? perto;
  final void Function(Campo) abrir;

  const _MapaDosCampos({required this.campos, required this.perto, required this.abrir});

  @override
  State<_MapaDosCampos> createState() => _MapaDosCamposState();
}

class _MapaDosCamposState extends State<_MapaDosCampos> {
  Campo? _escolhido;

  @override
  Widget build(BuildContext context) {
    final escolhido = widget.campos.contains(_escolhido) ? _escolhido : null;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Stack(
        children: [
          Mapa(
            opcoes: MapOptions(
              initialCameraFit: CameraFit.coordinates(
                coordinates: [for (final c in widget.campos) c.local],
                padding: const EdgeInsets.all(64),
                maxZoom: 15,
              ),
              maxZoom: 19,
              onTap: (_, _) => setState(() => _escolhido = null),
            ),
            camadas: [
              if (widget.perto != null) MarkerLayer(markers: [marcadorUtilizador(widget.perto!)]),
              MarkerClusterLayerWidget(
                options: MarkerClusterLayerOptions(
                  maxClusterRadius: 45,
                  size: const Size(48, 48),
                  padding: const EdgeInsets.all(64),
                  maxZoom: 16,
                  markers: [
                    for (final c in widget.campos)
                      marcadorCampo(
                        c.local,
                        nome: c.nome,
                        onTap: () => setState(() => _escolhido = c),
                      ),
                  ],
                  builder:
                      (_, marcadores) => CircleAvatar(
                        backgroundColor: Colors.orange,
                        child: Text(
                          '${marcadores.length}',
                          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                      ),
                ),
              ),
            ],
          ),
          if (escolhido != null)
            Positioned(
              left: margem,
              right: margem,
              bottom: 32,
              child: CardCampo(
                campo: escolhido,
                perto: widget.perto,
                onTap: () => widget.abrir(escolhido),
              ),
            ),
        ],
      ),
    );
  }
}
