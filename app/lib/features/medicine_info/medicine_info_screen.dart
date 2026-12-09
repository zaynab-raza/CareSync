import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot "Medicine info". Member 2.
class MedicineInfoScreen extends StatelessWidget {
  const MedicineInfoScreen({super.key, this.navIndex = 1, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareSyncHeader(
        title: 'Medicine information',
        titleSize: 17,
        leading: CareSyncIconButton(
          icon: Icons.arrow_back_ios_new,
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: CareSyncColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Row(children: const [
              Icon(Icons.search, size: 16, color: CareSyncColors.inkMuted),
              SizedBox(width: 10),
              Expanded(child: Text('Search medicine', style: TextStyle(fontFamily: 'InterTight', fontSize: 12, color: CareSyncColors.inkMuted))),
            ]),
          ),
          const SizedBox(height: CareSyncSpacing.md),
          _Section(title: 'Uses', body: 'Vitamin D3 supports bone strength, muscle function and immune health.'),
          const SizedBox(height: CareSyncSpacing.md),
          _Section(title: 'Dosage', body: 'Typically 1000 IU daily. Take with food for better absorption.'),
          const SizedBox(height: CareSyncSpacing.md),
          _Warning(),
          const SizedBox(height: CareSyncSpacing.section),
          CareSyncButton(label: 'Save medicine', expanded: true, onPressed: () {}),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 13.5, color: CareSyncColors.ink)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontFamily: 'InterTight', fontSize: 11, height: 1.5, color: CareSyncColors.inkMuted)),
        ]),
      );
}

class _Warning extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(14)),
        child: Row(children: const [
          Icon(Icons.warning_amber_rounded, size: 18, color: CareSyncColors.ink),
          SizedBox(width: 10),
          Expanded(child: Text('Not medical advice. Always follow your prescriber.', style: TextStyle(fontFamily: 'InterTight', fontSize: 11, color: CareSyncColors.ink))),
        ]),
      );
}
