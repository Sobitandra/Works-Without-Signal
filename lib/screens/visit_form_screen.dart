// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shop_visit.dart';
import '../state/visit_state.dart';
import '../theme/app_theme.dart';

class VisitFormScreen extends StatefulWidget {
  const VisitFormScreen({super.key});
  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();
  VisitOutcome? _outcome;
  bool _saving = false;
  late final DateTime _visitedAt = DateTime.now();

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate() || _outcome == null) {
      if (_outcome == null) setState(() {});
      return;
    }
    setState(() => _saving = true);
    final saved = await context.read<VisitState>().save(
      _shopController.text,
      _outcome!,
      _noteController.text,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save this visit. Your entries are still here.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final loc = MaterialLocalizations.of(context);
    final timestamp =
        'Visited ${loc.formatFullDate(_visitedAt)} at ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(_visitedAt))}';

    return Scaffold(
      appBar: AppBar(title: const Text('Log a visit')),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: colors.syncedBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.offline_pin_outlined,
                          size: 18,
                          color: colors.syncedFg,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Saved on this device right away, even without signal.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.syncedFg,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Visit details',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _shopController,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Shop name',
                              hintText: 'e.g. Corner Mart',
                              prefixIcon: Icon(Icons.storefront_outlined),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Enter a shop name'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<VisitOutcome>(
                            initialValue: _outcome,
                            decoration: const InputDecoration(
                              labelText: 'Outcome',
                              prefixIcon: Icon(Icons.flag_outlined),
                            ),
                            items: VisitOutcome.values
                                .map(
                                  (o) => DropdownMenuItem(
                                    value: o,
                                    child: Text(o.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _outcome = value),
                            validator: (value) =>
                                value == null ? 'Choose an outcome' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _noteController,
                            textInputAction: TextInputAction.done,
                            maxLines: 3,
                            minLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Note (optional)',
                              hintText: 'Add follow-up details or order notes',
                              alignLabelWithHint: true,
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(bottom: 24),
                                child: Icon(Icons.notes_rounded),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            timestamp,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: _saving
                          ? SizedBox(
                              key: const ValueKey('saving-icon'),
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(
                              Icons.save_outlined,
                              key: ValueKey('save-icon'),
                            ),
                    ),
                    label: Text(_saving ? 'Saving…' : 'Save visit'),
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
