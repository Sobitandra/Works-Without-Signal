import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/shop_visit.dart';

class VisitStore {
  VisitStore(this.database);
  final Database database;

  static Future<VisitStore> open() async {
    final root = await getDatabasesPath();
    final db = await openDatabase(p.join(root, 'visits.db'), version: 1,
        onCreate: (db, _) async {
      await db.execute('''CREATE TABLE visits (
        id TEXT PRIMARY KEY, shop_name TEXT NOT NULL, outcome TEXT NOT NULL,
        note TEXT NOT NULL, visited_at TEXT NOT NULL,
        sync_status TEXT NOT NULL, attempt_count INTEGER NOT NULL
      )''');
    });
    await db.update('visits', {'sync_status': SyncStatus.pending.name},
        where: 'sync_status = ?', whereArgs: [SyncStatus.syncing.name]);
    return VisitStore(db);
  }

  Future<void> insert(ShopVisit visit) => database.insert('visits', visit.toMap());

  Future<List<ShopVisit>> all() async {
    final rows = await database.query('visits', orderBy: 'visited_at DESC');
    return rows.map(ShopVisit.fromMap).toList();
  }

  Future<List<ShopVisit>> sendableOldestFirst() async {
    final rows = await database.query('visits',
        where: 'sync_status IN (?, ?)',
        whereArgs: [SyncStatus.pending.name, SyncStatus.failed.name],
        orderBy: 'visited_at ASC');
    return rows.map(ShopVisit.fromMap).toList();
  }

  Future<void> setStatus(String id, SyncStatus status, {int? attempts}) async {
    await database.update('visits', {
      'sync_status': status.name,
      if (attempts != null) 'attempt_count': attempts,
    }, where: 'id = ?', whereArgs: [id]);
  }
}
