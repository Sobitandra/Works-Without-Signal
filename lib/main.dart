// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/sync_stub.dart';
import 'data/visit_store.dart';
import 'screens/today_screen.dart';
import 'state/visit_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) =>
          VisitState(openStore: VisitStore.open, stub: SyncStub())
            ..initialize(),
      child: const FieldVisitsApp(),
    ),
  );
}

class FieldVisitsApp extends StatelessWidget {
  const FieldVisitsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Works Without Signal',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    home: const TodayScreen(),
  );
}
