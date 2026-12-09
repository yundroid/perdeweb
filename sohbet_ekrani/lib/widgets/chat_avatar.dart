import 'package:flutter/material.dart';

import '../models.dart';

/// Üst bardaki yuvarlak avatar: ikon ya da harf gösterir.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({super.key, required this.settings, this.radius = 20});

  final AvatarSettings settings;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final letters = settings.letters.trim();
    final showLetters = settings.mode == AvatarMode.letters && letters.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: settings.backgroundColor,
      child: showLetters
          ? Padding(
              padding: const EdgeInsets.all(4),
              child: FittedBox(
                child: Text(
                  letters,
                  style: TextStyle(
                    color: settings.foregroundColor,
                    fontWeight: FontWeight.w600,
                    fontSize: radius * 0.8,
                  ),
                ),
              ),
            )
          : Icon(settings.icon,
              color: settings.foregroundColor, size: radius * 0.9),
    );
  }
}
