import 'package:flutter/material.dart';
import 'data/db.dart';
import 'screens/folders_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.init(); // open & prepopulate DB
  runApp(const CardOrganizerApp());
}

class CardOrganizerApp extends StatelessWidget {
  const CardOrganizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Card Organizer',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.red),
      home: const FoldersScreen(),
    );
  }
}
