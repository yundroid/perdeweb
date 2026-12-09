import 'package:flutter/material.dart';

import '../models.dart';

const kOutgoingColor = Color(0xFFD9FDD3);
const kIncomingColor = Colors.white;
const kReadTickColor = Color(0xFF53BDEB);
const kMetaColor = Color(0xFF667781);

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.showTail,
    this.onTap,
  });

  final ChatMessage message;

  /// Aynı kişiden gelen mesaj grubunun ilkiyse balonun kuyruğu çizilir.
  final bool showTail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.65;
    const textStyle = TextStyle(fontSize: 14.5, color: Color(0xFF111B21));
    // Saat + tik alanının genişliği; metnin son satırı buna yer bırakır.
    final metaWidth = isMe ? 58.0 : 40.0;

    final bubble = CustomPaint(
      painter: _BubblePainter(
        color: isMe ? kOutgoingColor : kIncomingColor,
        isMe: isMe,
        showTail: showTail,
      ),
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth, minWidth: 60),
        padding: const EdgeInsets.fromLTRB(9, 6, 7, 6),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: message.text),
                  WidgetSpan(child: SizedBox(width: metaWidth, height: 14)),
                ]),
                style: textStyle,
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatTime(message.time),
                    style: const TextStyle(fontSize: 11, color: kMetaColor),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 3),
                    _StatusTicks(status: message.status),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        top: showTail ? 10 : 2,
        bottom: 2,
        left: 16,
        right: 16,
      ),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: bubble,
        ),
      ),
    );
  }
}

class _StatusTicks extends StatelessWidget {
  const _StatusTicks({required this.status});

  final MessageStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sent:
        return const Icon(Icons.done, size: 15, color: kMetaColor);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 15, color: kMetaColor);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 15, color: kReadTickColor);
    }
  }
}

/// Yuvarlatılmış balon + üst köşede küçük kuyruk.
class _BubblePainter extends CustomPainter {
  _BubblePainter({
    required this.color,
    required this.isMe,
    required this.showTail,
  });

  final Color color;
  final bool isMe;
  final bool showTail;

  static const _r = 7.5;
  static const _tail = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.13)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6);

    final path = Path();
    final rect = RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: Radius.circular(showTail && !isMe ? 0 : _r),
      topRight: Radius.circular(showTail && isMe ? 0 : _r),
      bottomLeft: const Radius.circular(_r),
      bottomRight: const Radius.circular(_r),
    );
    path.addRRect(rect);

    if (showTail) {
      final tail = Path();
      if (isMe) {
        tail
          ..moveTo(size.width - 1, 0)
          ..lineTo(size.width + _tail, 0)
          ..lineTo(size.width - 1, _tail + 2)
          ..close();
      } else {
        tail
          ..moveTo(1, 0)
          ..lineTo(-_tail, 0)
          ..lineTo(1, _tail + 2)
          ..close();
      }
      path.addPath(tail, Offset.zero);
    }

    canvas.drawPath(path.shift(const Offset(0, 1)), shadow);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) =>
      old.color != color || old.isMe != isMe || old.showTail != showTail;
}
