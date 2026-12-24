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

/// The S and L of the name, the L one step below. For dark backgrounds and small spaces.
class SimboloSL extends StatelessWidget {
  final double altura;

  const SimboloSL({super.key, required this.altura});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'SPORTSLINK',
    child: CustomPaint(
      size: _PintorSL.medida * (altura / _PintorSL.medida.height),
      painter: const _PintorSL(),
    ),
  );
}

/// Same shapes as the letters of the logo: straight strokes, rounded only on the outside.
class _PintorSL extends CustomPainter {
  static const medida = Size(76, 54);

  const _PintorSL();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / medida.width, size.height / medida.height);
    final traco =
        Paint()
          ..color = const Color(0xFFFF9551)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8;
    const raio = Radius.circular(4);
    final s =
        Path()
          ..moveTo(36, 4)
          ..lineTo(8, 4)
          ..arcToPoint(const Offset(4, 8), radius: raio, clockwise: false)
          ..lineTo(4, 14)
          ..arcToPoint(const Offset(8, 18), radius: raio, clockwise: false)
          ..lineTo(28, 18)
          ..arcToPoint(const Offset(32, 22), radius: raio)
          ..lineTo(32, 28)
          ..arcToPoint(const Offset(28, 32), radius: raio)
          ..lineTo(0, 32);
    final l =
        Path()
          ..moveTo(44, 18)
          ..lineTo(44, 46)
          ..arcToPoint(const Offset(48, 50), radius: raio, clockwise: false)
          ..lineTo(76, 50);
    canvas
      ..drawPath(s, traco)
      ..drawPath(l, traco);
  }

  @override
  bool shouldRepaint(_PintorSL oldDelegate) => false;
}
