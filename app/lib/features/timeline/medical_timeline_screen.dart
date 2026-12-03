import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot "Medical timeline". Member 1 (docs/WORK_DIVISION.md).
class MedicalTimelineScreen extends StatelessWidget {
  const MedicalTimelineScreen({super.key, this.navIndex = 2, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareSyncHeader(
        title: 'Medical timeline',
        titleSize: 19,
        trailing: CareSyncIconButton(icon: Icons.filter_list, tooltip: 'Filter', onPressed: () {}),
      ),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          _Summary(),
          const SizedBox(height: CareSyncSpacing.md),
          const Wrap(spacing: 8, children: [
            CareSyncChip(label: 'All', active: true),
            CareSyncChip(label: 'Visits'),
            CareSyncChip(label: 'Labs'),
            CareSyncChip(label: 'Imaging'),
            CareSyncChip(label: 'Prescriptions'),
          ]),
          const SizedBox(height: CareSyncSpacing.section),
          const _Year(label: '2026'),
          const _Entry(day: '18', month: 'JAN', title: 'General check-up', tag: 'Visit', subtitle: 'Dr. Maya Chen · Visit summary'),
          const _Entry(day: '09', month: 'JAN', title: 'Complete blood count', tag: 'Lab', subtitle: 'Meridian Lab · All results normal'),
          const _Entry(day: '04', month: 'JAN', title: 'Chest X-ray', tag: 'Imaging', subtitle: "St. Anne's Imaging · Clear"),
          const _Year(label: '2025'),
          const _Entry(day: '12', month: 'DEC', title: 'Amoxicillin 500 mg', tag: 'Rx', subtitle: 'Dr. Maya Chen · 7-day course'),
          const _Entry(day: '28', month: 'NOV', title: 'Cardiology consult', tag: 'Visit', subtitle: 'Dr. Elias Ward · Follow-up'),
          const SizedBox(height: CareSyncSpacing.md),
          CareSyncButton(label: 'Load earlier records', variant: CareSyncButtonVariant.outline, expanded: true, onPressed: () {}),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}

class _Summary extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: CareSyncColors.ink, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('HEALTH RECORDS', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1, color: CareSyncColors.accent)),
          SizedBox(height: 6),
          Text('12 records', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
          SizedBox(height: 4),
          Text('3 added this month · Updated today', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w500, fontSize: 10, color: CareSyncColors.accentMuted)),
        ]),
      );
}

class _Year extends StatelessWidget {
  const _Year({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 11, color: CareSyncColors.inkMuted)),
      );
}

class _Entry extends StatelessWidget {
  const _Entry({required this.day, required this.month, required this.title, required this.tag, required this.subtitle});

  final String day;
  final String month;
  final String title;
  final String tag;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: CareSyncSpacing.md),
        child: CareSyncCard(
          child: Row(children: [
            Container(
              width: 42, padding: const EdgeInsets.symmetric(vertical: 6), alignment: Alignment.center,
              decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                Text(day, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 15, color: CareSyncColors.ink)),
                Text(month, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 8.5, color: CareSyncColors.inkMuted)),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(title, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink))),
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(999)), child: Text(tag, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 8.5, color: CareSyncColors.ink))),
              ]),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
            ])),
          ]),
        ),
      );
}
