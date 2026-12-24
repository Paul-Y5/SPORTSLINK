import 'package:flutter/material.dart';

/// The name in black and orange. The black needs a light background, so it brings its own.
class Logotipo extends StatelessWidget {
  final double altura;

  const Logotipo({super.key, required this.altura});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: altura * 0.6, vertical: altura * 0.4),
    decoration: BoxDecoration(
      color: const Color(0xFFF2F2F2),
      borderRadius: BorderRadius.circular(altura * 0.4),
    ),
    child: Image.asset(
      'img/SPORTSLINK.png',
      height: altura,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'SPORTSLINK',
    ),
  );
}
