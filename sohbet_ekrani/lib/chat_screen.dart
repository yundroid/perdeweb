import 'package:flutter/material.dart';

import 'models.dart';
import 'widgets/avatar_editor.dart';
import 'widgets/chat_avatar.dart';
import 'widgets/chat_background.dart';
import 'widgets/message_bubble.dart';
import 'widgets/message_editor.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

enum _MenuAction { avatar, name, date, toggleNotice, sort, clear }

class _ChatScreenState extends State<ChatScreen> {
  String _contactName = '+90 532 419 34 52';
  AvatarSettings _avatar = AvatarSettings();

  /// Sohbetin üstündeki tarih göstergesi.
  DateTime _headerDate = DateTime(2026, 9, 30);
  bool _showEncryptionNotice = true;

  /// Yazılan yeni mesaj kimden gönderilecek: true = ben, false = karşı taraf.
  bool _sendAsMe = true;

  final _input = TextEditingController();
  final _scroll = ScrollController();
  int _nextId = 0;

  late final List<ChatMessage> _messages = [
    _msg('Ben yunus', true, 22, 28),
    _msg('Derken', false, 22, 38),
    _msg('yanlış mı oldu', true, 22, 38),
    _msg('Kemal senin no değil mi ?', true, 22, 38),
    _msg('Degil', false, 22, 38),
    _msg('tamam kusura bakma iyi akşamlar', true, 22, 39),
  ];

  ChatMessage _msg(String text, bool isMe, int h, int m) => ChatMessage(
        id: _nextId++,
        text: text,
        isMe: isMe,
        time: DateTime(2026, 9, 30, h, m),
      );

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- eylemler

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final now = DateTime.now();
    // Yeni mesaj, üstteki tarihte ve şu anki saatte eklenir.
    final time = DateTime(_headerDate.year, _headerDate.month, _headerDate.day,
        now.hour, now.minute);
    setState(() {
      _messages.add(ChatMessage(
        id: _nextId++,
        text: text,
        isMe: _sendAsMe,
        time: time,
      ));
      _input.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _editMessage(ChatMessage m) async {
    final result = await showMessageEditor(context, m);
    if (result == null) return;
    setState(() {
      switch (result) {
        case MessageDeleted():
          _messages.removeWhere((x) => x.id == m.id);
        case MessageSaved(:final text, :final isMe, :final time, :final status):
          m
            ..text = text
            ..isMe = isMe
            ..time = time
            ..status = status;
      }
    });
  }

  Future<void> _editAvatar() async {
    final s = await showAvatarEditor(context, _avatar);
    if (s != null) setState(() => _avatar = s);
  }

  Future<void> _editName() async {
    final c = TextEditingController(text: _contactName);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kişi adı / numara'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text),
              child: const Text('Kaydet')),
        ],
      ),
    );
    c.dispose();
    if (name != null && name.trim().isNotEmpty) {
      setState(() => _contactName = name.trim());
    }
  }

  Future<void> _editHeaderDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _headerDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Sohbet tarihini seç',
    );
    if (d == null || !mounted) return;
    final moveMessages = _messages.isNotEmpty &&
        await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Mesajlar da taşınsın mı?'),
                content: const Text(
                    'Mesajların tarihi de seçilen güne çekilsin mi? '
                    '(Saatleri değişmez.)'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Sadece gösterge')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Mesajları da taşı')),
                ],
              ),
            ) ==
            true;
    setState(() {
      _headerDate = d;
      if (moveMessages) {
        for (final m in _messages) {
          m.time = DateTime(d.year, d.month, d.day, m.time.hour, m.time.minute);
        }
      }
    });
  }

  Future<void> _onMenu(_MenuAction a) async {
    switch (a) {
      case _MenuAction.avatar:
        await _editAvatar();
      case _MenuAction.name:
        await _editName();
      case _MenuAction.date:
        await _editHeaderDate();
      case _MenuAction.toggleNotice:
        setState(() => _showEncryptionNotice = !_showEncryptionNotice);
      case _MenuAction.sort:
        setState(() => _messages.sort((a, b) => a.time.compareTo(b.time)));
      case _MenuAction.clear:
        setState(_messages.clear);
    }
  }

  // ---------------------------------------------------------------- arayüz

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: ChatBackground(
        child: Column(
          children: [
            Expanded(child: _buildMessageList()),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    const iconColor = Color(0xFF111B21);
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.black26,
      toolbarHeight: 64,
      titleSpacing: 0,
      leadingWidth: 68,
      leading: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Center(
          child: Tooltip(
            message: 'Avatarı düzenle',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _editAvatar,
              child: ChatAvatar(settings: _avatar),
            ),
          ),
        ),
      ),
      title: GestureDetector(
        onTap: _editName,
        child: Text(
          _contactName,
          style: const TextStyle(fontSize: 16, color: iconColor),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      actions: [
        IconButton(
            onPressed: () {},
            icon: const Icon(Icons.videocam_outlined, color: iconColor)),
        const SizedBox(width: 8),
        IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call_outlined, color: iconColor)),
        const SizedBox(width: 8),
        IconButton(
            onPressed: () {}, icon: const Icon(Icons.search, color: iconColor)),
        const SizedBox(width: 8),
        PopupMenuButton<_MenuAction>(
          icon: const Icon(Icons.more_vert, color: iconColor),
          onSelected: _onMenu,
          itemBuilder: (_) => [
            const PopupMenuItem(
                value: _MenuAction.avatar, child: Text('Avatarı düzenle')),
            const PopupMenuItem(
                value: _MenuAction.name, child: Text('Kişi adını düzenle')),
            const PopupMenuItem(
                value: _MenuAction.date, child: Text('Sohbet tarihini değiştir')),
            PopupMenuItem(
                value: _MenuAction.toggleNotice,
                child: Text(_showEncryptionNotice
                    ? 'Şifreleme notunu gizle'
                    : 'Şifreleme notunu göster')),
            const PopupMenuItem(
                value: _MenuAction.sort, child: Text('Mesajları saate göre sırala')),
            const PopupMenuItem(
                value: _MenuAction.clear, child: Text('Tüm mesajları sil')),
          ],
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      // 0: tarih göstergesi + şifreleme notu, sonrası mesajlar
      itemCount: _messages.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return _buildHeader();
        final m = _messages[i - 1];
        final prev = i >= 2 ? _messages[i - 2] : null;
        return MessageBubble(
          key: ValueKey(m.id),
          message: m,
          showTail: prev == null || prev.isMe != m.isMe,
          onTap: () => _editMessage(m),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            children: [
              GestureDetector(
                onTap: _editHeaderDate,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x1F000000),
                          blurRadius: 1,
                          offset: Offset(0, 1)),
                    ],
                  ),
                  child: Text(
                    formatDate(_headerDate),
                    style:
                        const TextStyle(fontSize: 12.5, color: Color(0xFF54656F)),
                  ),
                ),
              ),
              if (_showEncryptionNotice)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                  constraints: const BoxConstraints(maxWidth: 480),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0C2),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 1,
                          offset: Offset(0, 1)),
                    ],
                  ),
                  child: const Text.rich(
                    TextSpan(children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(Icons.lock,
                              size: 11, color: Color(0xFF54656F)),
                        ),
                      ),
                      TextSpan(
                          text: 'Messages and calls are end-to-end encrypted. '
                              'Only people in this chat can read, listen to, '
                              'or share them. '),
                      TextSpan(
                        text: 'Learn more',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3B4A54)),
                      ),
                    ]),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 12, height: 1.45, color: Color(0xFF54656F)),
                  ),
                ),
            ],
          ),
        );
  }

  Widget _buildInputBar() {
    const grey = Color(0xFF54656F);
    final hasText = _input.text.trim().isNotEmpty;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x1A000000), blurRadius: 2, offset: Offset(0, 1)),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.attach_file, color: grey)),
              IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.emoji_emotions_outlined, color: grey)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: _sendAsMe
                          ? 'Type a message'
                          : 'Type a message (karşı taraf)',
                      hintStyle: const TextStyle(color: Color(0xFF667781)),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
              // Gönderen / alıcı seçimi
              Tooltip(
                message: _sendAsMe
                    ? 'Gönderen olarak ekleniyor (dokun: alıcı)'
                    : 'Alıcı olarak ekleniyor (dokun: gönderen)',
                child: IconButton(
                  onPressed: () => setState(() => _sendAsMe = !_sendAsMe),
                  icon: Icon(
                    _sendAsMe ? Icons.call_made : Icons.call_received,
                    color: _sendAsMe
                        ? const Color(0xFF00A884)
                        : const Color(0xFF8696A0),
                  ),
                ),
              ),
              IconButton(
                onPressed: hasText ? _send : null,
                icon: Icon(hasText ? Icons.send : Icons.mic_none,
                    color: hasText ? const Color(0xFF00A884) : const Color(0xFF111B21)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
