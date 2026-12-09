import 'package:flutter/material.dart';

import 'chat_screen.dart';

void main() => runApp(const SohbetApp());

class SohbetApp extends StatelessWidget {
  const SohbetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sohbet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2B8EF7),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const ChatScreen(),
    );
  }
}
