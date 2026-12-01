import 'package:flutter/material.dart';

import 'app/theme/app_theme.dart';
import 'features/emergency/emergency_card_screen.dart';
import 'features/home/home_screen.dart';
import 'features/medicine_info/medicine_info_screen.dart';
import 'features/medicines/medicine_details_screen.dart';
import 'features/medicines/medicines_screen.dart';
import 'features/reminders/reminders_screen.dart';
import 'features/timeline/medical_timeline_screen.dart';

/// CareSync app shell + routes. One route per Penpot board.
class CareSyncApp extends StatefulWidget {
  const CareSyncApp({super.key});

  @override
  State<CareSyncApp> createState() => _CareSyncAppState();
}

class _CareSyncAppState extends State<CareSyncApp> {
  int _navIndex = 0;

  /// Penpot board names -> Flutter screens.
  static const List<_Route> routes = [
    _Route('/', 'Home'),
    _Route('/medicines', 'Medicines'),
    _Route('/medicines/details', 'Medicine details'),
    _Route('/timeline', 'Medical timeline'),
    _Route('/emergency', 'Emergency card'),
    _Route('/reminders', 'Reminders'),
    _Route('/medicine-info', 'Medicine info'),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareSync',
      theme: CareSyncTheme.light(),
      initialRoute: '/',
      routes: {
        '/': (_) => HomeScreen(navIndex: _navIndex, onNavTap: _onNavTap),
        '/medicines': (_) => MedicinesScreen(navIndex: _navIndex, onNavTap: _onNavTap),
        '/medicines/details': (_) => const MedicineDetailsScreen(),
        '/timeline': (_) => MedicalTimelineScreen(navIndex: _navIndex, onNavTap: _onNavTap),
        '/emergency': (_) => const EmergencyCardScreen(),
        '/reminders': (_) => const RemindersScreen(),
        '/medicine-info': (_) => const MedicineInfoScreen(),
      },
    );
  }

  void _onNavTap(int index) {
    // Home=0 Medicines=1 Records=2 Explore=3. Only the two designed screens have routes.
    setState(() => _navIndex = index);
  }
}

class _Route {
  const _Route(this.path, this.name);

  final String path;
  final String name;
}
