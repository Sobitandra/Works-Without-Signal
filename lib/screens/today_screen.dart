import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shop_visit.dart';
import '../state/visit_state.dart';
import 'visit_form_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<VisitState>(
        builder: (context, state, _) {
          final today = DateTime.now();
          bool isToday(ShopVisit v) {
            final local = v.visitedAt.toLocal();
            return local.year == today.year && local.month == today.month && local.day == today.day;
          }

          final todaysVisits = state.visits.where(isToday).toList()
            ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
          final earlier = state.visits.where((v) => !isToday(v) && v.syncStatus != SyncStatus.synced).toList()
            ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
          final canSync = state.visits.any((v) => v.syncStatus == SyncStatus.pending || v.syncStatus == SyncStatus.failed);
          return Scaffold(
            appBar: AppBar(title: const Text("Today's visits")),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: state.loading || state.error != null
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const VisitFormScreen())),
              icon: const Icon(Icons.add), label: const Text('Log visit'),
            ),
            body: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null && state.visits.isEmpty
                    ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.storage_rounded, size: 40), const SizedBox(height: 12),
                        Text(state.error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12), FilledButton(onPressed: state.initialize, child: const Text('Try again')),
                      ]))
                    : RefreshIndicator(
                        onRefresh: state.initialize,
                        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Simulate no signal'),
                            value: state.simulateNoSignal,
                            onChanged: state.setNoSignal,
                          ),
                          FilledButton.icon(
                            onPressed: !canSync || state.syncing ? null : state.sync,
                            icon: state.syncing ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.sync),
                            label: Text(state.syncing ? 'Syncing…' : 'Sync now'),
                          ),
                          if (todaysVisits.isEmpty && earlier.isEmpty)
                            const Padding(padding: EdgeInsets.only(top: 48), child: Column(children: [
                              Icon(Icons.storefront_outlined, size: 44), SizedBox(height: 12),
                              Text('No visits today. Log your first visit to get started.'),
                            ]))
                          else ...[
                            if (todaysVisits.isNotEmpty) ...[
                              const _SectionTitle('Today'),
                              ...todaysVisits.map((v) => _VisitTile(visit: v, onRetry: state.retry)),
                            ],
                            if (earlier.isNotEmpty) ...[
                              const _SectionTitle('Waiting from earlier'),
                              ...earlier.map((v) => _VisitTile(visit: v, onRetry: state.retry)),
                            ],
                          ],
                        ]),
                      ),
          );
        },
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      );
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.visit, required this.onRetry});
  final ShopVisit visit;
  final Future<void> Function(String) onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (visit.syncStatus) {
      SyncStatus.pending => (Icons.schedule, 'Pending'),
      SyncStatus.syncing => (Icons.sync, 'Syncing'),
      SyncStatus.synced => (Icons.cloud_done_outlined, 'Synced'),
      SyncStatus.failed => (Icons.cloud_off_outlined, 'Failed · ${visit.attemptCount} attempts'),
    };
    final date = visit.visitedAt.toLocal();
    final time = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(date));
    return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(visit.shopName, style: Theme.of(context).textTheme.titleMedium)), Text(time)]),
      const SizedBox(height: 4), Text(visit.outcome.label),
      if (visit.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(visit.note)),
      const SizedBox(height: 8),
      Row(children: [Icon(icon, size: 18), const SizedBox(width: 6), Expanded(child: Text(label)),
        if (visit.syncStatus == SyncStatus.failed) TextButton(onPressed: () => onRetry(visit.id), child: const Text('Retry')),
      ]),
    ])));
  }
}
