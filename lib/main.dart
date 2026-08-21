import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'store/notes_store.dart';
import 'theme.dart';
import 'widgets/term.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = NotesStore();
  await store.load();
  runApp(MiniNotesApp(store: store));
}

class MiniNotesApp extends StatelessWidget {
  final NotesStore store;

  const MiniNotesApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mininotes',
      debugShowCheckedModeBanner: false,
      theme: T.theme(),
      home: Scanlines(child: HomeScreen(store: store)),
    );
  }
}
