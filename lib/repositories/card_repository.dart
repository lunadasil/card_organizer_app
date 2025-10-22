import 'package:sqflite/sqflite.dart';
import '../data/db.dart';
import '../models/card_model.dart';  // contains class CardModel

class CardRepository {
  Future<List<CardModel>> getByFolder(int folderId) async {
    final d = await DatabaseHelper.instance.db;
    final rows = await d.query('cards',
        where: 'folderId = ?', whereArgs: [folderId], orderBy: 'id ASC');
    return rows.map((e) => CardModel.fromMap(e)).toList();
  }

  Future<List<CardModel>> getUnassigned() async {
    final d = await DatabaseHelper.instance.db;
    final rows = await d.query('cards',
        where: 'folderId IS NULL', orderBy: 'suit ASC, id ASC');
    return rows.map((e) => CardModel.fromMap(e)).toList();
  }

  Future<int> assignToFolder(int cardId, int folderId) async {
    final d = await DatabaseHelper.instance.db;
    return d.update('cards', {'folderId': folderId},
        where: 'id = ?', whereArgs: [cardId]);
  }

  Future<int> unassign(int cardId) async {
    final d = await DatabaseHelper.instance.db;
    return d.update('cards', {'folderId': null},
        where: 'id = ?', whereArgs: [cardId]);
  }

  Future<int> updateCard(CardModel c) async {
    final d = await DatabaseHelper.instance.db;
    return d.update('cards', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> deleteCard(int cardId) async {
    final d = await DatabaseHelper.instance.db;
    return d.delete('cards', where: 'id = ?', whereArgs: [cardId]);
  }

  Future<int> countInFolder(int folderId) async {
    final d = await DatabaseHelper.instance.db;
    final res = await d.rawQuery(
      'SELECT COUNT(*) as c FROM cards WHERE folderId = ?',
      [folderId],
    );
    return (res.first['c'] as int?) ?? 0;
  }
}
