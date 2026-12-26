import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shop_visit.dart';
import '../state/visit_state.dart';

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
      _shopController.text, _outcome!, _noteController.text,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save this visit. Your entries are still here.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Log a visit')),
        body: Form(
          key: _formKey,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            TextFormField(
              controller: _shopController,
              decoration: const InputDecoration(labelText: 'Shop name', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty ? 'Enter a shop name' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<VisitOutcome>(
              value: _outcome,
              decoration: const InputDecoration(labelText: 'Outcome', border: OutlineInputBorder()),
              items: VisitOutcome.values.map((o) => DropdownMenuItem(value: o, child: Text(o.label))).toList(),
              onChanged: (value) => setState(() => _outcome = value),
              validator: (value) => value == null ? 'Choose an outcome' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 18),
            Text('Visited ${MaterialLocalizations.of(context).formatFullDate(_visitedAt)} at ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_visitedAt))}'),
            const SizedBox(height: 24),
            FilledButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save_outlined), label: Text(_saving ? 'Saving…' : 'Save visit')),
          ]),
        ),
      );
}
