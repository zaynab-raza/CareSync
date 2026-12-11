import 'package:flutter/material.dart';

import 'app/theme/app_theme.dart';
import 'data/care_sync_store.dart';
import 'features/emergency/emergency_card_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/health_log/health_log_screen.dart';
import 'features/home/home_screen.dart';
import 'features/medicine_info/medicine_info_screen.dart';
import 'features/medicines/medicine_details_screen.dart';
import 'features/medicines/medicines_screen.dart';
import 'features/reminders/reminders_screen.dart';
import 'features/timeline/medical_timeline_screen.dart';

/// CareSync app shell. Member 1 (records/timeline/discovery) screens stay as-is;
/// Member 2 (medicines/reminders/emergency/health log) are backed by [store].
class CareSyncApp extends StatefulWidget {
  const CareSyncApp({super.key, required this.store});

  final CareSyncStore store;

  @override
  State<CareSyncApp> createState() => _CareSyncAppState();
}

class _CareSyncAppState extends State<CareSyncApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  int _navIndex = 0;

  static const List<String> _navRoutes = ['/', '/medicines', '/timeline', '/explore'];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'CareSync',
      theme: CareSyncTheme.light(),
      initialRoute: '/',
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final store = widget.store;
    Widget screen;
    switch (settings.name) {
      case '/':
        screen = HomeScreen(store: store, navIndex: _navIndex, onNavTap: _onNavTap);
      case '/medicines':
        screen = MedicinesScreen(store: store, navIndex: _navIndex, onNavTap: _onNavTap);
      case '/medicines/details':
        screen = MedicineDetailsScreen(
          store: store,
          medicineId: settings.arguments as String? ?? '',
          navIndex: _navIndex,
          onNavTap: _onNavTap,
        );
      case '/timeline':
        screen = MedicalTimelineScreen(navIndex: _navIndex, onNavTap: _onNavTap);
      case '/emergency':
        screen = EmergencyCardScreen(store: store, navIndex: _navIndex, onNavTap: _onNavTap);
      case '/reminders':
        screen = RemindersScreen(store: store, navIndex: _navIndex, onNavTap: _onNavTap);
      case '/medicine-info':
        screen = MedicineInfoScreen(
          store: store,
          medicineId: settings.arguments as String?,
          navIndex: _navIndex,
          onNavTap: _onNavTap,
        );
      case '/health-log':
        screen = HealthLogScreen(store: store, navIndex: _navIndex, onNavTap: _onNavTap);
      case '/explore':
        screen = ExploreScreen(navIndex: _navIndex, onNavTap: _onNavTap);
      default:
        screen = HomeScreen(store: store, navIndex: _navIndex, onNavTap: _onNavTap);
    }
    return MaterialPageRoute(builder: (_) => screen, settings: settings);
  }

  void _onNavTap(int index) {
    if (index < 0 || index >= _navRoutes.length) return;
    setState(() => _navIndex = index);
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      _navRoutes[index],
      (route) => false,
    );
  }
}
