import 'package:flutter/material.dart';

import '../models.dart';

// Tema renkleri: mavi giden balon, açık gri gelen balon.
const kOutgoingColor = Color(0xFF2B8EF7);
const kIncomingColor = Color(0xFFEDEDED);
const kOutgoingText = Colors.white;
const kIncomingText = Color(0xFF111B21);
const kIncomingMeta = Color(0xFF667781);
const kOutgoingMeta = Color(0xE6FFFFFF);

class MessageBubble extends StatefulWidget {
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
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final isMe = message.isMe;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.65;
    final textStyle = TextStyle(
      fontSize: 14.5,
      color: isMe ? kOutgoingText : kIncomingText,
    );
    final metaColor = isMe ? kOutgoingMeta : kIncomingMeta;
    // Saat + tik alanının genişliği; metnin son satırı buna yer bırakır.
    final metaWidth = isMe ? 58.0 : 40.0;

    final bubble = CustomPaint(
      painter: _BubblePainter(
        color: isMe ? kOutgoingColor : kIncomingColor,
        isMe: isMe,
        showTail: widget.showTail,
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
                    style: TextStyle(fontSize: 11, color: metaColor),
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

    // Fareyle üzerine gelince balonun yanında beliren tepki (emoji) düğmesi.
    final reaction = AnimatedOpacity(
      opacity: _hover ? 1 : 0,
      duration: const Duration(milliseconds: 120),
      child: Container(
        width: 26,
        height: 26,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Color(0x29000000), blurRadius: 2, offset: Offset(0, 1)),
          ],
        ),
        child: const Icon(Icons.sentiment_satisfied_alt_outlined,
            size: 18, color: Color(0xFF54656F)),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        top: widget.showTail ? 10 : 2,
        bottom: 2,
        left: 16,
        right: 16,
      ),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: isMe ? [reaction, bubble] : [bubble, reaction],
            ),
          ),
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
        return const Icon(Icons.done, size: 15, color: Color(0xB3FFFFFF));
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 15, color: Color(0xB3FFFFFF));
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 15, color: Colors.white);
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

  static const _r = 8.0;
  static const _tail = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    var path = Path()
      ..addRRect(RRect.fromRectAndCorners(
        Offset.zero & size,
        topLeft: Radius.circular(showTail && !isMe ? 0 : _r),
        topRight: Radius.circular(showTail && isMe ? 0 : _r),
        bottomLeft: const Radius.circular(_r),
        bottomRight: const Radius.circular(_r),
      ));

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
      // Kuyruk ile balonu tek şekil olarak birleştir. (addPath kullanılınca
      // soldaki kuyruğun çizim yönü ters olduğundan üst üste gelen ince
      // şerit boş kalıyor ve balonla kuyruk arasında boşluk görünüyordu.)
      path = Path.combine(PathOperation.union, path, tail);
    }

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) =>
      old.color != color || old.isMe != isMe || old.showTail != showTail;
}
