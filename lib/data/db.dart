import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';


class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    return _db = await _open();
  }

  Future<void> init() async {
    await db; // triggers open & prepopulate once
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'card_organizer.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (d, v) async {
        await _createSchema(d);
        await _prepopulate(d);
      },
    );
  }

  Future<void> _createSchema(Database d) async {
    // folders table
    await d.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        previewImage TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // cards table
    await d.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        suit TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        folderId INTEGER,
        createdAt TEXT NOT NULL,
        FOREIGN KEY(folderId) REFERENCES folders(id)
      )
    ''');
  }

  Future<void> _prepopulate(Database d) async {
    final now = DateTime.now().toIso8601String();
    // Required suit folders:contentReference[oaicite:3]{index=3}:contentReference[oaicite:4]{index=4}
    final suits = ['Hearts', 'Spades', 'Diamonds', 'Clubs'];
    for (final s in suits) {
      await d.insert('folders', {
        'name': s,
        'previewImage': null,
        'createdAt': now,
      });
    }

    // A *small* deck to keep things light in-class (you can extend to full 13):
    // Use placeholder image URLs (you can swap for your own later).
    // Keeping the deck unassigned (folderId = NULL) so users add them into folders.
    final sampleRanks = ['Ace', '2', '3', 'King']; // extend as desired
    for (final suit in suits) {
      for (final rank in sampleRanks) {
        final name = '$rank of $suit';
        final url =
            'https://raw.githubusercontent.com/hayeah/playing-cards-assets/master/png/$suit/${rank.toLowerCase()}.png';
        await d.insert('cards', {
          'name': name,
          'suit': suit,
          'imageUrl': url,
          'folderId': null,
          'createdAt': now,
        });
      }
    }
  }
}
