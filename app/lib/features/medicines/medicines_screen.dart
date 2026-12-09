import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot "Medicines". Member 2 (docs/WORK_DIVISION.md).
class MedicinesScreen extends StatelessWidget {
  const MedicinesScreen({super.key, this.navIndex = 1, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareSyncHeader(
        title: 'Medicines',
        trailing: CareSyncIconButton(
          icon: Icons.add,
          filled: true,
          tooltip: 'Add medicine',
          onPressed: () {},
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          _SearchField(),
          const SizedBox(height: CareSyncSpacing.md),
          const Wrap(spacing: 8, children: [
            CareSyncChip(label: 'All', active: true),
            CareSyncChip(label: 'Today'),
            CareSyncChip(label: 'Active'),
            CareSyncChip(label: 'Expired'),
          ]),
          const SizedBox(height: CareSyncSpacing.section),
          _Schedule(),
          const SizedBox(height: CareSyncSpacing.section),
          _WeekCard(),
          const SizedBox(height: CareSyncSpacing.section),
          _AllMeds(),
          const SizedBox(height: CareSyncSpacing.section),
          _Pharmacy(),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}

class _SearchField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: CareSyncColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(children: const [
        Icon(Icons.search, size: 16, color: CareSyncColors.inkMuted),
        SizedBox(width: 10),
        Text('Search medicines or conditions', style: TextStyle(fontFamily: 'InterTight', fontSize: 12, color: CareSyncColors.inkMuted)),
      ]),
    );
  }
}

class _Schedule extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const doses = [
      ('8:00 AM', 'Omega-3', '1 softgel', 'Taken', false),
      ('9:00 AM', 'Vitamin D3', '1 capsule', 'Take now', true),
      ('9:00 PM', 'Magnesium', '1 tablet', 'Upcoming', false),
    ];
    return CareSyncCard.raised(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [Text("Today's schedule", style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)), Spacer(), Text('2 of 3 taken', style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted))]),
        const SizedBox(height: 6),
        const Text('Mon, 18 January', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 10.5, color: CareSyncColors.ink)),
        const SizedBox(height: 12),
        for (final d in doses) ...[
          Row(children: [
            SizedBox(width: 58, child: Text(d.$1, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 10, color: CareSyncColors.ink))),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.$2, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink)),
              Text(d.$3, style: const TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
            ])),
            _DoseTag(label: d.$4, highlight: d.$5),
          ]),
          const SizedBox(height: 10),
        ],
      ]),
    );
  }
}

class _DoseTag extends StatelessWidget {
  const _DoseTag({required this.label, required this.highlight});
  final String label;
  final bool highlight;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: highlight ? CareSyncColors.ink : CareSyncColors.pale, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 9.5, color: highlight ? CareSyncColors.surface : CareSyncColors.ink)),
      );
}

class _WeekCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CareSyncCard(
      child: Row(children: const [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('This week', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink)),
          Text('6 of 7 doses on time', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
        ]),
        Spacer(),
        Text('86%', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 15, color: CareSyncColors.ink)),
      ]),
    );
  }
}

class _AllMeds extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const meds = [
      ('Vitamin D3', '1 capsule · Daily', '24 left'),
      ('Omega-3', '1 softgel · Daily', '18 left'),
      ('Omeprazole', '1 capsule · Before breakfast', '6 left'),
    ];
    return CareSyncCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [Text('All medicines', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)), Spacer(), Text('5 active', style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted))]),
        const SizedBox(height: 12),
        for (final m in meds) ...[
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.$1, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 13, color: CareSyncColors.ink)),
              Text(m.$2, style: const TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
            ])),
            Text(m.$3, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 9.5, color: CareSyncColors.ink)),
          ]),
          const Divider(height: 16, color: CareSyncColors.accentPale),
        ],
      ]),
    );
  }
}

class _Pharmacy extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CareSyncCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('Meridian Pharmacy', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink)),
        SizedBox(height: 2),
        Text('Open until 9:00 PM · 0.8 km away', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
      ]),
    );
  }
}
