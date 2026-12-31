import 'package:flutter/material.dart';

/// Pièces « tournées » en 3D, dessinées dans un repère 100 x 125.
class PiecePainter extends CustomPainter {
  final String type; // p, n, b, r, q, k
  final bool white;
  final bool fit;
  PiecePainter(this.type, this.white, {this.fit = false});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (fit) {
      canvas.scale(size.width / 100, size.height / 125);
    } else {
      canvas.translate(0, -size.height * .25);
      canvas.scale(size.width / 100, size.height / 100);
    }

    // ombre, lumière, teinte, ombre propre, reflet du bord
    final c = white
        ? const [0xFF9C8461, 0xFFFFFFF8, 0xFFEBDDBD, 0xFFA98F68, 0xFFDCC9A2]
        : const [0xFF07090F, 0xFF8D9AB5, 0xFF2F374A, 0xFF0C0F18, 0xFF4A556E];
    final colors = [for (final v in c) Color(v)];

    void solid(Path p) {
      final b = p.getBounds();
      // Dégradé cylindrique.
      canvas.drawPath(
          p,
          Paint()
            ..shader = LinearGradient(
                    colors: colors, stops: const [0, .3, .55, .88, 1])
                .createShader(b));
      // Lumière venant du haut, ombre en bas.
      canvas.drawPath(
          p,
          Paint()
            ..shader = const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x40FFFFFF), Color(0x00000000), Color(0x55000000)])
                .createShader(b));
      // Reflet brillant.
      canvas.save();
      canvas.clipPath(p);
      canvas.drawOval(
          Rect.fromLTWH(b.left + b.width * .22, b.top + b.height * .1,
              b.width * .13, b.height * .55),
          Paint()
            ..color = Colors.white.withOpacity(white ? .85 : .5)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
      canvas.restore();
      canvas.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .8
            ..color = colors[0]);
    }

    void ball(double y, double r) => solid(
        Path()..addOval(Rect.fromCircle(center: Offset(50, y), radius: r)));
    void disc(double y, double w, double h) => solid(Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(50 - w / 2, y, w, h), Radius.elliptical(h, h / 2))));
    // Fût courbe entre deux largeurs.
    void stem(double top, double bottom, double wTop, double wBottom) =>
        solid(Path()
          ..moveTo(50 - wTop / 2, top)
          ..lineTo(50 + wTop / 2, top)
          ..cubicTo(50 + wTop / 2, bottom - 18, 50 + wBottom / 3,
              bottom - 10, 50 + wBottom / 2, bottom)
          ..lineTo(50 - wBottom / 2, bottom)
          ..cubicTo(50 - wBottom / 3, bottom - 10, 50 - wTop / 2,
              bottom - 18, 50 - wTop / 2, top)
          ..close());

    canvas.drawOval(
        const Rect.fromLTWH(20, 108, 74, 17),
        Paint()
          ..color = Colors.black45
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));

    // Socle à étages, commun à toutes les pièces.
    disc(107, 66, 13);
    disc(100, 56, 10);
    disc(96, 46, 7);

    switch (type) {
      case 'p':
        stem(66, 98, 18, 42);
        disc(62, 32, 7);
        ball(49, 15);
      case 'r':
        stem(50, 98, 32, 44);
        disc(46, 40, 8);
        solid(Path()
          ..addPolygon(const [
            Offset(27, 28), Offset(37, 28), Offset(37, 35), Offset(45, 35),
            Offset(45, 28), Offset(55, 28), Offset(55, 35), Offset(63, 35),
            Offset(63, 28), Offset(73, 28), Offset(70, 48), Offset(30, 48),
          ], true));
      case 'n':
        solid(Path()
          ..moveTo(30, 98)
          ..cubicTo(30, 80, 52, 76, 50, 61)
          ..cubicTo(42, 66, 36, 64, 30, 70)
          ..cubicTo(22, 74, 15, 64, 21, 57)
          ..cubicTo(30, 48, 36, 36, 46, 30)
          ..lineTo(50, 15)
          ..lineTo(57, 27)
          ..lineTo(63, 20)
          ..lineTo(64, 31)
          ..cubicTo(84, 44, 80, 74, 70, 98)
          ..close());
        final line = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = colors[0];
        // Crinière, œil, naseau et bouche.
        for (var i = 0; i < 4; i++) {
          canvas.drawArc(Rect.fromLTWH(54, 34 + i * 12.0, 22, 16), -1.2, 1.5,
              false, line);
        }
        canvas.drawCircle(const Offset(45, 41), 2.8, Paint()..color = colors[0]);
        canvas.drawCircle(const Offset(44, 40), .9, Paint()..color = Colors.white);
        canvas.drawCircle(const Offset(25, 61), 1.4, line);
        canvas.drawLine(const Offset(23, 67), const Offset(33, 63), line);
      case 'b':
        stem(62, 98, 16, 42);
        disc(58, 34, 7);
        solid(Path()
          ..moveTo(50, 20)
          ..cubicTo(76, 36, 72, 56, 60, 59)
          ..lineTo(40, 59)
          ..cubicTo(28, 56, 24, 36, 50, 20)
          ..close());
        ball(17, 5);
        canvas.drawLine(
            const Offset(58, 30),
            const Offset(46, 46),
            Paint()
              ..strokeWidth = 3
              ..color = colors[0]);
      case 'q':
        stem(48, 98, 17, 44);
        disc(45, 36, 7);
        solid(Path()
          ..addPolygon(const [
            Offset(26, 22), Offset(38, 32), Offset(42, 16), Offset(50, 30),
            Offset(58, 16), Offset(62, 32), Offset(74, 22), Offset(63, 46),
            Offset(37, 46),
          ], true));
        for (final x in const [26.0, 42.0, 58.0, 74.0]) {
          canvas.drawCircle(
              Offset(x, x == 26 || x == 74 ? 22 : 16), 3, Paint()..color = colors[2]);
        }
        ball(13, 5.5);
      case 'k':
        stem(46, 98, 20, 46);
        disc(42, 38, 8);
        stem(28, 42, 36, 22);
        disc(25, 40, 6);
        disc(4, 8, 22);
        disc(9, 24, 8);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PiecePainter old) =>
      old.type != type || old.white != white || old.fit != fit;
}