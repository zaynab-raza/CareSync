import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot "Reminders". Member 2 (docs/WORK_DIVISION.md).
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key, this.navIndex = 1, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareSyncHeader(
        title: 'Reminders',
        leading: CareSyncIconButton(
          icon: Icons.arrow_back_ios_new,
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        trailing: CareSyncIconButton(
          icon: Icons.add,
          filled: true,
          tooltip: 'Add reminder',
          onPressed: () {},
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          _Summary(),
          const SizedBox(height: CareSyncSpacing.md),
          const Wrap(spacing: 8, children: [CareSyncChip(label: 'Today', active: true), CareSyncChip(label: 'This week'), CareSyncChip(label: 'All')]),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(title: 'Medicine reminders', trailing: '3 active', children: const [
            _ReminderRow(title: 'Vitamin D3', subtitle: 'Daily · 9:00 AM'),
            _ReminderRow(title: 'Omega-3', subtitle: 'Daily · 8:00 AM'),
            _ReminderRow(title: 'Magnesium', subtitle: 'Daily · 9:00 PM'),
          ]),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(title: 'Other reminders', trailing: '1', children: const [_ReminderRow(title: 'Refill Omeprazole', subtitle: '30 Jan · One time')]),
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
          Text('TODAY', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1, color: CareSyncColors.accent)),
          SizedBox(height: 6),
          Text('3 reminders', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
          SizedBox(height: 4),
          Text('Next: Magnesium · 9:00 PM', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w500, fontSize: 10, color: CareSyncColors.accentMuted)),
        ]),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.trailing, required this.children});
  final String title;
  final String trailing;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Text(title, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)), const Spacer(), Text(trailing, style: const TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted))]),
          const SizedBox(height: 10),
          ...children,
        ]),
      );
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 12, color: CareSyncColors.ink)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
          ])),
          const Icon(Icons.chevron_right, size: 16, color: CareSyncColors.inkMuted),
        ]),
      );
}
