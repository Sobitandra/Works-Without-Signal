import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/sync_stub.dart';
import '../data/visit_store.dart';
import '../models/shop_visit.dart';

typedef StoreOpener = Future<VisitStoreBackend> Function();

class VisitState extends ChangeNotifier {
  VisitState({required this.openStore, required this.stub});
  final StoreOpener openStore;
  final SyncStub stub;
  VisitStoreBackend? _store;
  List<ShopVisit> visits = [];
  bool loading = true;
  bool syncing = false;
  String? error;
  bool simulateNoSignal = false;

  Future<void> initialize() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _store ??= await openStore();
      visits = await _store!.all();
    } catch (_) {
      error = 'The visit database could not be opened.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> save(String shopName, VisitOutcome outcome, String note) async {
    try {
      final store = _store ??= await openStore();
      final visit = ShopVisit(
        id: const Uuid().v4(),
        shopName: shopName.trim(),
        outcome: outcome,
        note: note.trim(),
        visitedAt: DateTime.now().toUtc(),
        syncStatus: SyncStatus.pending,
        attemptCount: 0,
      );
      await store.insert(visit);
      visits = await store.all();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void setNoSignal(bool value) {
    simulateNoSignal = value;
    notifyListeners();
  }

  Future<void> sync() async {
    if (syncing) return;
    final store = _store;
    if (store == null) return;
    syncing = true;
    notifyListeners();
    try {
      final queue = await store.sendableOldestFirst();
      for (final visit in queue) {
        await store.setStatus(visit.id, SyncStatus.syncing);
        visits = await store.all();
        notifyListeners();
        try {
          await stub.send(visit.id, noSignal: simulateNoSignal);
          await store.setStatus(visit.id, SyncStatus.synced);
        } catch (_) {
          await store.setStatus(
            visit.id,
            SyncStatus.failed,
            attempts: visit.attemptCount + 1,
          );
        }
        visits = await store.all();
        notifyListeners();
      }
    } catch (_) {
      error = 'Sync could not complete. Try again.';
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  Future<void> retry(String id) async {
    if (syncing) return;
    await sync();
  }
}
