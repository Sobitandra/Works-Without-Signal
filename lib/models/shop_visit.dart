enum VisitOutcome { orderPlaced, noOrder, shopClosed }
enum SyncStatus { pending, syncing, synced, failed }

extension VisitOutcomeLabel on VisitOutcome {
  String get label => switch (this) {
        VisitOutcome.orderPlaced => 'Order placed',
        VisitOutcome.noOrder => 'No order',
        VisitOutcome.shopClosed => 'Shop closed',
      };
}

class ShopVisit {
  const ShopVisit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.visitedAt,
    required this.syncStatus,
    required this.attemptCount,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime visitedAt;
  final SyncStatus syncStatus;
  final int attemptCount;

  Map<String, Object?> toMap() => {
        'id': id,
        'shop_name': shopName,
        'outcome': outcome.name,
        'note': note,
        'visited_at': visitedAt.toUtc().toIso8601String(),
        'sync_status': syncStatus.name,
        'attempt_count': attemptCount,
      };

  factory ShopVisit.fromMap(Map<String, Object?> map) => ShopVisit(
        id: map['id']! as String,
        shopName: map['shop_name']! as String,
        outcome: VisitOutcome.values.byName(map['outcome']! as String),
        note: map['note']! as String,
        visitedAt: DateTime.parse(map['visited_at']! as String).toUtc(),
        syncStatus: SyncStatus.values.byName(map['sync_status']! as String),
        attemptCount: map['attempt_count']! as int,
      );
}
