import "dart:io";

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:works_without_signal/data/sync_stub.dart';
import 'package:works_without_signal/data/visit_store.dart';
import 'package:works_without_signal/models/shop_visit.dart';
import 'package:works_without_signal/screens/today_screen.dart';
import 'package:works_without_signal/screens/visit_form_screen.dart';
import 'package:works_without_signal/state/visit_state.dart';

Future<VisitStore> memoryStore() async => VisitStore(await databaseFactoryFfi.openDatabase(inMemoryDatabasePath,
    options: OpenDatabaseOptions(version: 1, onCreate: (db, _) async {
      await db.execute('''CREATE TABLE visits (
        id TEXT PRIMARY KEY, shop_name TEXT NOT NULL, outcome TEXT NOT NULL,
        note TEXT NOT NULL, visited_at TEXT NOT NULL, sync_status TEXT NOT NULL,
        attempt_count INTEGER NOT NULL)''');
    })));

void main() {
  sqfliteFfiInit();

  test('saved visit survives closing and reopening database', () async {
    final path = '${Directory.systemTemp.path}/visit_restart_${DateTime.now().microsecondsSinceEpoch}.db';
    final db1 = await databaseFactoryFfi.openDatabase(path, options: OpenDatabaseOptions(version: 1, onCreate: (db, _) async {
      await db.execute('''CREATE TABLE visits (id TEXT PRIMARY KEY, shop_name TEXT NOT NULL, outcome TEXT NOT NULL, note TEXT NOT NULL, visited_at TEXT NOT NULL, sync_status TEXT NOT NULL, attempt_count INTEGER NOT NULL)''');
    }));
    final store1 = VisitStore(db1);
    await store1.insert(ShopVisit(id: 'one', shopName: 'Corner', outcome: VisitOutcome.noOrder, note: '', visitedAt: DateTime.now().toUtc(), syncStatus: SyncStatus.pending, attemptCount: 0));
    await db1.close();
    final db2 = await databaseFactoryFfi.openDatabase(path);
    expect((await VisitStore(db2).all()).single.shopName, 'Corner');
    await db2.close();
    await databaseFactoryFfi.deleteDatabase(path);
  });

  test('failed sync can retry and lost reply remains idempotent', () async {
    final store = await memoryStore();
    final stub = SyncStub(delay: Duration.zero);
    final state = VisitState(openStore: () async => store, stub: stub);
    await state.initialize();
    await state.save('Shop', VisitOutcome.orderPlaced, '');
    final visit = state.visits.single;
    stub.failIds.add(visit.id);
    await state.sync();
    expect(state.visits.single.syncStatus, SyncStatus.failed);
    expect(state.visits.single.attemptCount, 1);
    stub.loseReplyOnceIds.add(visit.id);
    await state.sync();
    expect(state.visits.single.syncStatus, SyncStatus.failed);
    await state.sync();
    expect(state.visits.single.syncStatus, SyncStatus.synced);
    expect(stub.savedIds, {visit.id});
    await store.database.close();
  });

  test('concurrent sync calls only send each visit once and continue past failures', () async {
    final store = await memoryStore();
    final stub = SyncStub(delay: const Duration(milliseconds: 1));
    final state = VisitState(openStore: () async => store, stub: stub);
    await state.initialize();
    await state.save('A', VisitOutcome.noOrder, '');
    await state.save('B', VisitOutcome.shopClosed, '');
    final failedId = state.visits.first.id;
    stub.failIds.add(failedId);
    await Future.wait([state.sync(), state.sync()]);
    expect(state.visits.where((v) => v.syncStatus == SyncStatus.synced).length, 1);
    expect(state.visits.where((v) => v.syncStatus == SyncStatus.failed).length, 1);
    await store.database.close();
  });

  testWidgets('form validates required values and saves once on double tap', (tester) async {
    final store = await memoryStore();
    final state = VisitState(openStore: () async => store, stub: SyncStub(delay: Duration.zero));
    await state.initialize();
    await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: const MaterialApp(home: VisitFormScreen())));
    await tester.tap(find.text('Save visit'));
    await tester.pump();
    expect(find.text('Enter a shop name'), findsOneWidget);
    expect(find.text('Choose an outcome'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Corner');
    await tester.tap(find.byType(DropdownButtonFormField<VisitOutcome>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order placed').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save visit'));
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(state.visits.length, 1);
    await store.database.close();
  });

  testWidgets('today and earlier unsynced visits appear in separate sections', (tester) async {
    final store = await memoryStore();
    final now = DateTime.now();
    await store.insert(ShopVisit(id: 'today', shopName: 'Today shop', outcome: VisitOutcome.noOrder, note: '', visitedAt: now.toUtc(), syncStatus: SyncStatus.pending, attemptCount: 0));
    await store.insert(ShopVisit(id: 'yesterday', shopName: 'Old shop', outcome: VisitOutcome.shopClosed, note: '', visitedAt: now.subtract(const Duration(days: 1)).toUtc(), syncStatus: SyncStatus.failed, attemptCount: 2));
    final state = VisitState(openStore: () async => store, stub: SyncStub(delay: Duration.zero));
    await state.initialize();
    await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: const MaterialApp(home: TodayScreen())));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Waiting from earlier'), findsOneWidget);
    expect(find.text('Today shop'), findsOneWidget);
    expect(find.text('Old shop'), findsOneWidget);
    await store.database.close();
  });
}
