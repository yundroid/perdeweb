import 'package:flutter/material.dart';

/// Mesajın iletim durumu (tik işaretleri).
enum MessageStatus { sent, delivered, read }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
    this.status = MessageStatus.read,
  });

  final int id;
  String text;

  /// true: gönderen (sağda, yeşil balon) — false: alıcı (solda, beyaz balon)
  bool isMe;
  DateTime time;
  MessageStatus status;
}

/// Avatarın içinde ne gösterileceği.
enum AvatarMode { icon, letters }

class AvatarSettings {
  AvatarSettings({
    this.mode = AvatarMode.icon,
    this.backgroundColor = const Color(0xFFF7DCCB),
    this.foregroundColor = const Color(0xFF8A5A44),
    this.icon = Icons.person,
    this.letters = '',
  });

  AvatarMode mode;
  Color backgroundColor;
  Color foregroundColor;
  IconData icon;
  String letters;

  AvatarSettings copy() => AvatarSettings(
        mode: mode,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        icon: icon,
        letters: letters,
      );
}

String two(int n) => n.toString().padLeft(2, '0');

/// 22:38
String formatTime(DateTime t) => '${two(t.hour)}:${two(t.minute)}';

/// 9/30/2026
String formatDate(DateTime d) => '${d.month}/${d.day}/${d.year}';

/// 30.09.2026 22:38
String formatDateTime(DateTime d) =>
    '${two(d.day)}.${two(d.month)}.${d.year} ${formatTime(d)}';
