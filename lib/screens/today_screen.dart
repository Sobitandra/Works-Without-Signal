// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shop_visit.dart';
import '../state/visit_state.dart';
import '../theme/app_theme.dart';
import 'visit_form_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<VisitState>(
    builder: (context, state, _) {
      final today = DateTime.now();
      bool isToday(ShopVisit v) {
        final local = v.visitedAt.toLocal();
        return local.year == today.year &&
            local.month == today.month &&
            local.day == today.day;
      }

      final todaysVisits = state.visits.where(isToday).toList()
        ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
      final earlier =
          state.visits
              .where((v) => !isToday(v) && v.syncStatus != SyncStatus.synced)
              .toList()
            ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));

      final pendingCount = state.visits
          .where(
            (v) =>
                v.syncStatus == SyncStatus.pending ||
                v.syncStatus == SyncStatus.syncing,
          )
          .length;
      final failedCount = state.visits
          .where((v) => v.syncStatus == SyncStatus.failed)
          .length;
      final canSync = pendingCount > 0 || failedCount > 0;
      final dateLabel = MaterialLocalizations.of(context).formatMediumDate(today);

      return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Today's visits"),
              Text(
                dateLabel,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: state.loading || state.error != null
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const VisitFormScreen(),
                  ),
                ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Log visit'),
        ),
        body: SafeArea(
          top: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: state.loading && state.visits.isEmpty
                ? const Center(
                    key: ValueKey('loading'),
                    child: CircularProgressIndicator(),
                  )
                : state.error != null && state.visits.isEmpty
                ? _ErrorState(
                    key: const ValueKey('error'),
                    message: state.error!,
                    onRetry: state.initialize,
                  )
                : RefreshIndicator(
                    key: const ValueKey('content'),
                    onRefresh: state.initialize,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          children: [
                            _SyncControlPanel(
                              todayCount: todaysVisits.length,
                              pendingCount: pendingCount,
                              failedCount: failedCount,
                              simulateNoSignal: state.simulateNoSignal,
                              syncing: state.syncing,
                              canSync: canSync,
                              onToggleNoSignal: state.setNoSignal,
                              onSync: state.sync,
                            ),
                            if (todaysVisits.isEmpty && earlier.isEmpty)
                              const _EmptyState()
                            else ...[
                              if (todaysVisits.isNotEmpty) ...[
                                _SectionHeader(
                                  title: 'Today',
                                  count: todaysVisits.length,
                                ),
                                for (
                                  var i = 0;
                                  i < todaysVisits.length;
                                  i++
                                ) ...[
                                  _VisitTile(
                                    visit: todaysVisits[i],
                                    isToday: true,
                                    onRetry: state.retry,
                                  ),
                                  if (i != todaysVisits.length - 1)
                                    const SizedBox(height: 12),
                                ],
                              ],
                              if (earlier.isNotEmpty) ...[
                                _SectionHeader(
                                  title: 'Waiting from earlier',
                                  count: earlier.length,
                                ),
                                for (var i = 0; i < earlier.length; i++) ...[
                                  _VisitTile(
                                    visit: earlier[i],
                                    isToday: false,
                                    onRetry: state.retry,
                                  ),
                                  if (i != earlier.length - 1)
                                    const SizedBox(height: 12),
                                ],
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      );
    },
  );
}

class _SyncControlPanel extends StatelessWidget {
  const _SyncControlPanel({
    required this.todayCount,
    required this.pendingCount,
    required this.failedCount,
    required this.simulateNoSignal,
    required this.syncing,
    required this.canSync,
    required this.onToggleNoSignal,
    required this.onSync,
  });

  final int todayCount;
  final int pendingCount;
  final int failedCount;
  final bool simulateNoSignal;
  final bool syncing;
  final bool canSync;
  final ValueChanged<bool> onToggleNoSignal;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final queued = pendingCount + failedCount;

    final statusSummary = syncing
        ? 'Sending queued visits one at a time…'
        : simulateNoSignal
        ? 'No-signal simulation is on. Sync attempts will fail.'
        : queued == 0
        ? 'Everything is synced.'
        : '$queued ${queued == 1 ? 'visit' : 'visits'} waiting to sync';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Logged today',
                    value: todayCount,
                    fg: colors.syncedFg,
                    bg: colors.syncedBg,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: 'Pending',
                    value: pendingCount,
                    fg: colors.pendingFg,
                    bg: colors.pendingBg,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: 'Failed',
                    value: failedCount,
                    fg: failedCount > 0 ? colors.failedFg : colors.neutralFg,
                    bg: failedCount > 0 ? colors.failedBg : colors.neutralBg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: !canSync || syncing ? null : onSync,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: syncing
                          ? SizedBox(
                              key: const ValueKey('syncing-icon'),
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(
                              Icons.sync_rounded,
                              key: ValueKey('sync-icon'),
                              size: 18,
                            ),
                    ),
                    label: Text(syncing ? 'Syncing…' : 'Sync now'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: simulateNoSignal
                    ? colors.warningBannerBg
                    : colors.neutralBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    simulateNoSignal
                        ? Icons.signal_wifi_off_rounded
                        : queued == 0
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_queue_rounded,
                    size: 15,
                    color: simulateNoSignal
                        ? colors.warningBannerFg
                        : colors.neutralFg,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      statusSummary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: simulateNoSignal
                            ? colors.warningBannerFg
                            : colors.neutralFg,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            MergeSemantics(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onToggleNoSignal(!simulateNoSignal),
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Icon(
                        simulateNoSignal
                            ? Icons.wifi_off_rounded
                            : Icons.wifi_rounded,
                        size: 18,
                        color: simulateNoSignal
                            ? colors.warningBannerFg
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Simulate no signal',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Switch.adaptive(
                        value: simulateNoSignal,
                        onChanged: onToggleNoSignal,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.fg,
    required this.bg,
  });

  final String label;
  final int value;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(
              '$value',
              style: theme.textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8, left: 2, right: 2),
      child: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: colors.neutralBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.neutralFg,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({
    required this.visit,
    required this.isToday,
    required this.onRetry,
  });

  final ShopVisit visit;
  final bool isToday;
  final Future<void> Function(String) onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final loc = MaterialLocalizations.of(context);

    final (syncIcon, syncLabel, syncFg, syncBg) = switch (visit.syncStatus) {
      SyncStatus.pending => (
        Icons.schedule_rounded,
        'Pending',
        colors.pendingFg,
        colors.pendingBg,
      ),
      SyncStatus.syncing => (
        Icons.sync_rounded,
        'Syncing',
        colors.syncingFg,
        colors.syncingBg,
      ),
      SyncStatus.synced => (
        Icons.cloud_done_outlined,
        'Synced',
        colors.syncedFg,
        colors.syncedBg,
      ),
      SyncStatus.failed => (
        Icons.cloud_off_outlined,
        'Failed · ${visit.attemptCount} ${visit.attemptCount == 1 ? 'attempt' : 'attempts'}',
        colors.failedFg,
        colors.failedBg,
      ),
    };

    final (outcomeIcon, outcomeFg, outcomeBg) = switch (visit.outcome) {
      VisitOutcome.orderPlaced => (
        Icons.check_circle_outline_rounded,
        colors.syncedFg,
        colors.syncedBg,
      ),
      VisitOutcome.noOrder => (
        Icons.remove_circle_outline_rounded,
        colors.neutralFg,
        colors.neutralBg,
      ),
      VisitOutcome.shopClosed => (
        Icons.door_front_door_outlined,
        colors.pendingFg,
        colors.pendingBg,
      ),
    };

    final localDate = visit.visitedAt.toLocal();
    final timeStr = loc.formatTimeOfDay(TimeOfDay.fromDateTime(localDate));
    final whenLabel = isToday
        ? timeStr
        : '${loc.formatShortMonthDay(localDate)}, $timeStr';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    visit.shopName,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  whenLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _StatusChip(
              icon: outcomeIcon,
              label: visit.outcome.label,
              fg: outcomeFg,
              bg: outcomeBg,
            ),
            if (visit.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                visit.note,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: _StatusChip(
                    icon: syncIcon,
                    label: syncLabel,
                    fg: syncFg,
                    bg: syncBg,
                  ),
                ),
                if (visit.syncStatus == SyncStatus.failed) ...[
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => onRetry(visit.id),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.failedFg,
                      backgroundColor: colors.failedBg,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Retry'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.fg,
    required this.bg,
  });

  final IconData icon;
  final String label;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.syncedBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.storefront_outlined,
                  size: 28,
                  color: colors.syncedFg,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No visits logged yet',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'No visits today. Log your first visit to get started.',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.failedBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.storage_rounded,
                      size: 26,
                      color: colors.failedFg,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Storage unavailable',
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
