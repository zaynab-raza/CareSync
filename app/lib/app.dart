import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/theme/app_theme.dart';
import 'features/emergency/emergency_card_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/home/home_screen.dart';
import 'features/medicine_info/medicine_info_screen.dart';
import 'features/medicines/medicine_details_screen.dart';
import 'features/medicines/medicines_screen.dart';
import 'features/reminders/reminders_screen.dart';
import 'features/timeline/medical_timeline_screen.dart';
import 'features/vault/vault_screen.dart';
import 'features/visit_summary/visit_summary_screen.dart';
import 'models/vault_document.dart';
import 'models/visit_summary.dart';

/// CareSync app shell + routes. One route per Penpot board.
///
/// Bottom nav (CareSyncNavBar) is wired to real navigation:
///   0 Home -> /            1 Medicines -> /medicines
///   2 Records -> /timeline  3 Explore -> /explore
class CareSyncApp extends StatefulWidget {
  const CareSyncApp({super.key});

  @override
  State<CareSyncApp> createState() => _CareSyncAppState();
}

class _CareSyncAppState extends State<CareSyncApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  int _navIndex = 0;

  /// Bottom-nav routes, in nav order.
  static const List<String> _navRoutes = ['/', '/medicines', '/timeline', '/explore'];

  /// Penpot board names -> Flutter screens.
  static const List<_Route> routes = [
    _Route('/', 'Home'),
    _Route('/medicines', 'Medicines'),
    _Route('/medicines/details', 'Medicine details'),
    _Route('/timeline', 'Medical timeline'),
    _Route('/vault', 'Medical vault'),
    _Route('/visit-summary', 'Doctor visit summary'),
    _Route('/emergency', 'Emergency card'),
    _Route('/reminders', 'Reminders'),
    _Route('/medicine-info', 'Medicine info'),
    _Route('/explore', 'Explore'),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<DocumentStore>(create: (_) => DocumentStore.instance),
        ChangeNotifierProvider<VisitSummaryStore>(create: (_) => VisitSummaryStore.instance),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'CareSync',
        theme: CareSyncTheme.light(),
        initialRoute: '/',
        routes: {
          '/': (_) => HomeScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/medicines': (_) => MedicinesScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/medicines/details': (_) => MedicineDetailsScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/timeline': (_) => MedicalTimelineScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/vault': (_) => VaultScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/visit-summary': (_) => VisitSummaryScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/emergency': (_) => EmergencyCardScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/reminders': (_) => RemindersScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/medicine-info': (_) => MedicineInfoScreen(navIndex: _navIndex, onNavTap: _onNavTap),
          '/explore': (context) {
      final argument = ModalRoute.of(context)?.settings.arguments;
      return ExploreScreen(
        navIndex: _navIndex,
        onNavTap: _onNavTap,
        initialQuery: argument is String ? argument : null,
      );
    },
        },
      ),
    );
  }

  void _onNavTap(int index) {
    // Home=0 Medicines=1 Records=2 Explore=3.
    if (index < 0 || index >= _navRoutes.length) return;
    setState(() => _navIndex = index);

    final navigator = _navigatorKey.currentState;
    final route = _navRoutes[index];

    // Avoid stacking the same route repeatedly.
    navigator?.pushNamed(route);
  }
}

class _Route {
  const _Route(this.path, this.name);

  final String path;
  final String name;
}
