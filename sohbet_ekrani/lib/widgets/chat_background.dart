import 'dart:math';

import 'package:flutter/material.dart';

/// Sohbet arka planındaki soluk "doodle" desenini çizer.
class ChatBackground extends StatelessWidget {
  const ChatBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DoodlePainter(),
      child: child,
    );
  }
}

class _DoodlePainter extends CustomPainter {
  static const _bg = Color(0xFFF2EDE5);
  static const _ink = Color(0xFFE2DACD);

  static const _icons = <IconData>[
    Icons.sentiment_satisfied_alt_outlined,
    Icons.local_cafe_outlined,
    Icons.camera_alt_outlined,
    Icons.favorite_border,
    Icons.music_note_outlined,
    Icons.star_border,
    Icons.cloud_outlined,
    Icons.pedal_bike_outlined,
    Icons.wb_sunny_outlined,
    Icons.icecream_outlined,
    Icons.sports_soccer_outlined,
    Icons.local_florist_outlined,
    Icons.headphones_outlined,
    Icons.cake_outlined,
    Icons.flight_outlined,
    Icons.pets_outlined,
    Icons.lightbulb_outline,
    Icons.home_outlined,
    Icons.edit_outlined,
    Icons.mail_outline,
    Icons.beach_access_outlined,
    Icons.extension_outlined,
    Icons.watch_later_outlined,
    Icons.calculate_outlined,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _bg);
    final rnd = Random(7); // sabit tohum: desen her çizimde aynı kalır
    const step = 64.0;
    var row = 0;
    for (double y = 0; y < size.height + step; y += step, row++) {
      final shift = row.isOdd ? step / 2 : 0.0;
      for (double x = -step / 2; x < size.width + step; x += step) {
        final icon = _icons[rnd.nextInt(_icons.length)];
        final iconSize = 22.0 + rnd.nextDouble() * 12;
        final angle = (rnd.nextDouble() - 0.5) * 0.9;
        final tp = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: iconSize,
              color: _ink,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas.save();
        canvas.translate(x + shift, y + (rnd.nextDouble() - 0.5) * 14);
        canvas.rotate(angle);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
