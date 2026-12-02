import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot "Medicine details".
class MedicineDetailsScreen extends StatelessWidget {
  const MedicineDetailsScreen({super.key, this.navIndex = 1, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareSyncHeader(
        title: 'Medicine details',
        titleSize: 18,
        leading: CareSyncIconButton(
          icon: Icons.arrow_back_ios_new,
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        trailing: CareSyncIconButton(icon: Icons.more_horiz, tooltip: 'More', onPressed: () {}),
      ),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          _Hero(),
          const SizedBox(height: CareSyncSpacing.section),
          _Doses(),
          const SizedBox(height: CareSyncSpacing.section),
          _About(),
          const SizedBox(height: CareSyncSpacing.section),
          _Prescriber(),
          const SizedBox(height: CareSyncSpacing.md),
          _Expiry(),
          const SizedBox(height: CareSyncSpacing.section),
          CareSyncButton(label: 'Edit medicine', expanded: true, onPressed: () {}),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}

class _Hero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: CareSyncColors.ink, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('Vitamin D3', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 23, color: Colors.white)),
        SizedBox(height: 4),
        Text('1000 IU · Capsule · 30 count', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w500, fontSize: 11, color: CareSyncColors.accentMuted)),
        SizedBox(height: 16),
        Row(children: [
          _Stat(label: 'DOSAGE', value: '1 capsule'),
          SizedBox(width: 10),
          _Stat(label: 'FREQUENCY', value: 'Daily'),
          SizedBox(width: 10),
          _Stat(label: 'ROUTE', value: 'Oral'),
        ]),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: CareSyncColors.inkDeep, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, color: CareSyncColors.accent)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 11.5, color: Colors.white)),
          ]),
        ),
      );
}

class _Doses extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const doses = [('8:00 AM', 'After breakfast', 'Taken'), ('2:00 PM', 'After lunch', 'Taken'), ('9:00 PM', 'Before bed', 'Take')];
    return CareSyncCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [Text("Today's doses", style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)), Spacer(), Text('2 of 3', style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted))]),
        const SizedBox(height: 12),
        for (final d in doses) ...[
          Row(children: [
            SizedBox(width: 56, child: Text(d.$1, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 10.5, color: CareSyncColors.ink))),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.$2, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 12, color: CareSyncColors.ink)),
              Text('1 capsule', style: const TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: d.$3 == 'Taken' ? CareSyncColors.pale : CareSyncColors.ink, borderRadius: BorderRadius.circular(999)), child: Text(d.$3, style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 9.5, color: d.$3 == 'Taken' ? CareSyncColors.ink : Colors.white))),
          ]),
          const SizedBox(height: 10),
        ],
      ]),
    );
  }
}

class _About extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('About this medicine', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)),
          SizedBox(height: 8),
          Text('Supports bone strength, muscle function and immune health. Take with food for better absorption.', style: TextStyle(fontFamily: 'InterTight', fontSize: 11.5, height: 1.5, color: CareSyncColors.inkMuted)),
        ]),
      );
}

class _Prescriber extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Row(children: const [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Dr. Maya Chen', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink)),
            Text('Prescriber · 2 refills left', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
          ])),
        ]),
      );
}

class _Expiry extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('Expires 01 March 2026', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12, color: CareSyncColors.ink)),
          SizedBox(height: 2),
          Text('42 days left · 24 capsules remaining', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
        ]),
      );
}
