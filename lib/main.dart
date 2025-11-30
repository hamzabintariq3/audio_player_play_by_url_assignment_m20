import 'package:flutter/material.dart';

import 'music_player.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorSchemeSeed:  Colors.indigo.shade800,
        brightness: Brightness.dark,
      ),
      home: MusicPlayScreen(),
    );
  }
}
