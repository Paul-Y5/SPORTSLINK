import 'package:flutter/material.dart';

enum Separador { inicio, campos, partidas, reservas, perfil }

/// Which tab of the main screen is showing.
class Navegacao extends ValueNotifier<Separador> {
  Navegacao() : super(Separador.inicio);

  /// Closes the screens on top and shows a tab.
  void abrir(BuildContext context, Separador separador) {
    value = separador;
    Navigator.of(context).popUntil((rota) => rota.isFirst);
  }
}
