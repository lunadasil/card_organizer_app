import 'package:sqflite/sqflite.dart';
import '../data/db.dart';
import '../models/folder.dart';

class FolderRepository {
  Future<List<Folder>> getAll() async {
    final d = await DatabaseHelper.instance.db;
    final rows = await d.query('folders', orderBy: 'id ASC');
    return rows.map((e) => Folder.fromMap(e)).toList();
  }

  Future<int> countCards(int folderId) async {
    final d = await DatabaseHelper.instance.db;
    final res = await d.rawQuery(
      'SELECT COUNT(*) as c FROM cards WHERE folderId = ?',
      [folderId],
    );
    return (res.first['c'] as int?) ?? 0;
  }

  Future<void> updatePreviewImage(int folderId) async {
    final d = await DatabaseHelper.instance.db;
    final firstCard = await d.query(
      'cards',
      where: 'folderId = ?',
      whereArgs: [folderId],
      orderBy: 'id ASC',
      limit: 1,
    );
    final preview = firstCard.isNotEmpty ? firstCard.first['imageUrl'] as String : null;
    await d.update(
      'folders',
      {'previewImage': preview},
      where: 'id = ?',
      whereArgs: [folderId],
    );
  }

  // Bonus: rename / delete folder (optional per brief):contentReference[oaicite:5]{index=5}
  Future<int> rename(int folderId, String newName) async {
    final d = await DatabaseHelper.instance.db;
    return d.update('folders', {'name': newName}, where: 'id = ?', whereArgs: [folderId]);
  }

  // Optional delete pattern (delete cards then folder):contentReference[oaicite:6]{index=6}
  Future<void> deleteCascade(int folderId) async {
    final d = await DatabaseHelper.instance.db;
    await d.transaction((txn) async {
      await txn.delete('cards', where: 'folderId = ?', whereArgs: [folderId]);
      await txn.delete('folders', where: 'id = ?', whereArgs: [folderId]);
    });
  }
}
