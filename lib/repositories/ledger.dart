import 'package:sqflite/sqflite.dart';

import '../models/entry.dart';

class Ledger {
  late Database db;
  Future<void> open() async {
    db = await openDatabase(
      'my_hissab.db',
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE entries(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,category TEXT NOT NULL,income INTEGER NOT NULL,day TEXT NOT NULL,amount INTEGER NOT NULL CHECK(amount>0))',
        );
        await db.execute('CREATE INDEX by_day ON entries(day DESC,id DESC)');
      },
    );
  }

  Future<List<Entry>> read() async => (await db.query(
    'entries',
    orderBy: 'day DESC,id DESC',
  )).map(Entry.read).toList();
  Future<void> save(Entry e) async {
    if (e.id == null) {
      await db.insert('entries', e.row);
    } else {
      await db.update('entries', e.row, where: 'id=?', whereArgs: [e.id]);
    }
  }

  Future<void> remove(int id) async {
    await db.delete('entries', where: 'id=?', whereArgs: [id]);
  }
}
