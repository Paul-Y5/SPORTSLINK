import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/controllers/navegacao.dart';
import 'package:sports_link/screens/inicio.dart';
import 'package:sports_link/screens/list_campos.dart';
import 'package:sports_link/screens/minhas_reservas.dart';
import 'package:sports_link/screens/partidas_page.dart';
import 'package:sports_link/screens/perfil_page.dart';

/// Main screen: the five areas of the app and the bar that moves between them.
class Principal extends StatefulWidget {
  const Principal({super.key});

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  /// Tabs already opened. The others only load their data when first needed.
  final Set<Separador> _abertos = {};

  @override
  void initState() {
    super.initState();
    context.read<Localizacao>().carregar();
  }

  @override
  Widget build(BuildContext context) {
    final navegacao = context.watch<Navegacao>();
    final atual = navegacao.value;
    _abertos.add(atual);
    return PopScope(
      canPop: atual == Separador.inicio,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) navegacao.value = Separador.inicio;
      },
      child: Scaffold(
        body: IndexedStack(
          index: atual.index,
          children: [
            for (final s in Separador.values)
              if (!_abertos.contains(s))
                const SizedBox.shrink()
              else
                switch (s) {
                  Separador.inicio => const InicioPage(),
                  Separador.campos => const ListCampos(),
                  Separador.partidas => const PartidasPage(),
                  Separador.reservas => const MinhasReservasPage(),
                  Separador.perfil => const PerfilPage(),
                },
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: atual.index,
          onDestinationSelected: (i) => navegacao.value = Separador.values[i],
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início',
            ),
            NavigationDestination(
              icon: Icon(Icons.place_outlined),
              selectedIcon: Icon(Icons.place),
              label: 'Campos',
            ),
            NavigationDestination(icon: Icon(Icons.sports_soccer), label: 'Partidas'),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Reservas',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
