import 'package:flutter/material.dart';

import '../models.dart';
import 'chat_avatar.dart';

const _bgColors = <Color>[
  Color(0xFFF7DCCB),
  Color(0xFFDFE5E7),
  Color(0xFFCFE9BA),
  Color(0xFFBDE3F2),
  Color(0xFFFFD6E0),
  Color(0xFFFFE8A3),
  Color(0xFFD9CCF4),
  Color(0xFF25D366),
  Color(0xFF128C7E),
  Color(0xFF075E54),
  Color(0xFF3B82F6),
  Color(0xFFE53935),
  Color(0xFFFB8C00),
  Color(0xFF6D4C41),
  Color(0xFF607D8B),
  Color(0xFF212121),
];

const _fgColors = <Color>[
  Color(0xFF8A5A44),
  Colors.white,
  Color(0xFF111B21),
  Color(0xFF54656F),
  Color(0xFF128C7E),
  Color(0xFF1565C0),
  Color(0xFFC62828),
  Color(0xFF6A1B9A),
];

const _avatarIcons = <IconData>[
  Icons.person,
  Icons.person_outline,
  Icons.face,
  Icons.face_3,
  Icons.face_6,
  Icons.group,
  Icons.groups,
  Icons.business,
  Icons.store,
  Icons.favorite,
  Icons.star,
  Icons.pets,
  Icons.school,
  Icons.work,
  Icons.home,
  Icons.sports_soccer,
  Icons.local_hospital,
  Icons.support_agent,
  Icons.smart_toy,
  Icons.camera_alt,
];

/// Avatarın rengini, ikonunu ve harflerini düzenleyen alt sayfa.
/// Kaydedilirse yeni [AvatarSettings] döner.
Future<AvatarSettings?> showAvatarEditor(
    BuildContext context, AvatarSettings current) {
  return showModalBottomSheet<AvatarSettings>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AvatarEditor(initial: current.copy()),
  );
}

class _AvatarEditor extends StatefulWidget {
  const _AvatarEditor({required this.initial});

  final AvatarSettings initial;

  @override
  State<_AvatarEditor> createState() => _AvatarEditorState();
}

class _AvatarEditorState extends State<_AvatarEditor> {
  late final AvatarSettings s = widget.initial;
  late final TextEditingController _letters =
      TextEditingController(text: s.letters);

  @override
  void dispose() {
    _letters.dispose();
    super.dispose();
  }

  Widget _colorRow(List<Color> colors, Color selected, ValueChanged<Color> on) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in colors)
          GestureDetector(
            onTap: () => setState(() => on(c)),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: c.toARGB32() == selected.toARGB32()
                      ? Theme.of(context).colorScheme.primary
                      : Colors.black12,
                  width: c.toARGB32() == selected.toARGB32() ? 3 : 1,
                ),
              ),
            ),
          ),
      ],
    );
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: ChatAvatar(settings: s, radius: 40)),
            const SizedBox(height: 16),
            Center(
              child: SegmentedButton<AvatarMode>(
                segments: const [
                  ButtonSegment(
                      value: AvatarMode.icon,
                      icon: Icon(Icons.emoji_emotions_outlined),
                      label: Text('Simge')),
                  ButtonSegment(
                      value: AvatarMode.letters,
                      icon: Icon(Icons.text_fields),
                      label: Text('Harf')),
                ],
                selected: {s.mode},
                onSelectionChanged: (v) => setState(() => s.mode = v.first),
              ),
            ),
            const SizedBox(height: 16),
            if (s.mode == AvatarMode.letters) ...[
              TextField(
                controller: _letters,
                maxLength: 3,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Avatar harfleri',
                  hintText: 'Örn: YK',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => s.letters = v),
              ),
            ] else ...[
              Text('Simge', style: label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final ic in _avatarIcons)
                    IconButton.filledTonal(
                      isSelected: ic == s.icon,
                      onPressed: () => setState(() => s.icon = ic),
                      icon: Icon(ic),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text('Arka plan rengi', style: label),
            const SizedBox(height: 8),
            _colorRow(_bgColors, s.backgroundColor,
                (c) => s.backgroundColor = c),
            const SizedBox(height: 16),
            Text('Simge / harf rengi', style: label),
            const SizedBox(height: 8),
            _colorRow(_fgColors, s.foregroundColor,
                (c) => s.foregroundColor = c),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Vazgeç'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, s),
                    child: const Text('Kaydet'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
