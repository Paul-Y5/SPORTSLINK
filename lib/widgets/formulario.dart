import 'package:flutter/material.dart';

/// Form that stays quiet until the first failed attempt. From then on each message goes away as
/// soon as the user corrects the field.
class Formulario extends StatefulWidget {
  final Widget child;

  const Formulario({super.key, required this.child});

  @override
  State<Formulario> createState() => FormularioState();
}

class FormularioState extends State<Formulario> {
  final _form = GlobalKey<FormState>();
  bool _tentou = false;

  bool validar() {
    final valido = _form.currentState!.validate();
    if (!valido) setState(() => _tentou = true);
    return valido;
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    autovalidateMode: _tentou ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
    child: widget.child,
  );
}
