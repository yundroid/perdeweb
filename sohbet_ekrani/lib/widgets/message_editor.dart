import 'package:flutter/material.dart';

import '../models.dart';

/// Mesaj düzenleme sayfasının sonucu.
sealed class MessageEditResult {}

class MessageSaved extends MessageEditResult {
  MessageSaved(this.text, this.isMe, this.time, this.status);
  final String text;
  final bool isMe;
  final DateTime time;
  final MessageStatus status;
}

class MessageDeleted extends MessageEditResult {}

/// Bir mesajın metnini, göndereni, tarih/saatini ve durumunu düzenler;
/// mesajı silmeye de izin verir.
Future<MessageEditResult?> showMessageEditor(
    BuildContext context, ChatMessage message) {
  return showModalBottomSheet<MessageEditResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _MessageEditor(message: message),
  );
}

class _MessageEditor extends StatefulWidget {
  const _MessageEditor({required this.message});

  final ChatMessage message;

  @override
  State<_MessageEditor> createState() => _MessageEditorState();
}

class _MessageEditorState extends State<_MessageEditor> {
  late final TextEditingController _text =
      TextEditingController(text: widget.message.text);
  late bool _isMe = widget.message.isMe;
  late DateTime _time = widget.message.time;
  late MessageStatus _status = widget.message.status;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _time,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      setState(() =>
          _time = DateTime(d.year, d.month, d.day, _time.hour, _time.minute));
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null) {
      setState(() => _time =
          DateTime(_time.year, _time.month, _time.day, t.hour, t.minute));
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Mesaj silinsin mi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true && mounted) Navigator.pop(context, MessageDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.titleSmall;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Mesajı düzenle',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _text,
              autofocus: false,
              minLines: 1,
              maxLines: 6,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Mesaj',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('Kimden', style: label),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                    value: true,
                    icon: Icon(Icons.call_made),
                    label: Text('Gönderen (ben)')),
                ButtonSegment(
                    value: false,
                    icon: Icon(Icons.call_received),
                    label: Text('Alıcı (karşı taraf)')),
              ],
              selected: {_isMe},
              onSelectionChanged: (v) => setState(() => _isMe = v.first),
            ),
            const SizedBox(height: 16),
            Text('Tarih ve saat', style: label),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                        '${two(_time.day)}.${two(_time.month)}.${_time.year}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(formatTime(_time)),
                  ),
                ),
              ],
            ),
            if (_isMe) ...[
              const SizedBox(height: 16),
              Text('Durum', style: label),
              const SizedBox(height: 8),
              SegmentedButton<MessageStatus>(
                segments: const [
                  ButtonSegment(
                      value: MessageStatus.sent,
                      icon: Icon(Icons.done),
                      label: Text('Gönderildi')),
                  ButtonSegment(
                      value: MessageStatus.delivered,
                      icon: Icon(Icons.done_all),
                      label: Text('İletildi')),
                  ButtonSegment(
                      value: MessageStatus.read,
                      icon: Icon(Icons.done_all, color: Color(0xFF53BDEB)),
                      label: Text('Okundu')),
                ],
                selected: {_status},
                onSelectionChanged: (v) => setState(() => _status = v.first),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: _confirmDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Sil'),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Vazgeç'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _text.text.trim().isEmpty
                      ? null
                      : () => Navigator.pop(
                            context,
                            MessageSaved(
                                _text.text.trim(), _isMe, _time, _status),
                          ),
                  child: const Text('Kaydet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
