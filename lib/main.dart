import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/sync_stub.dart';
import 'data/visit_store.dart';
import 'screens/today_screen.dart';
import 'state/visit_state.dart';

void main() {
  runApp(ChangeNotifierProvider(
    create: (_) => VisitState(openStore: VisitStore.open, stub: SyncStub())..initialize(),
    child: const FieldVisitsApp(),
  ));
}

class FieldVisitsApp extends StatelessWidget {
  const FieldVisitsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Field visits',
        theme: ThemeData(colorSchemeSeed: const Color(0xff176b5b), useMaterial3: true),
        home: const TodayScreen(),
      );
}
