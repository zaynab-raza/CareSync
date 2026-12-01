import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot "Home" (390x950). Real copy from the design file.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.navIndex = 0, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: CareSyncSpacing.section),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeHeader(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _DoseHero(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _QuickActions(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _AppointmentRow(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _Vault(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _WeekCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: CareSyncColors.ink,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('CareSync', style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 15, color: Colors.white)),
              const Spacer(),
              _Chip(label: 'Health Card', light: true),
            ],
          ),
          const SizedBox(height: 18),
          const Text('WEDNESDAY, 2 DECEMBER', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 9.5, letterSpacing: 1.2, color: CareSyncColors.accentMuted)),
          const SizedBox(height: 4),
          const Text('Good morning, User', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 24, color: Colors.white)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: CareSyncColors.inkDeep, borderRadius: BorderRadius.circular(14)),
            child: Row(children: const [
              Icon(Icons.search, size: 16, color: CareSyncColors.accentMuted),
              SizedBox(width: 10),
              Expanded(child: Text('Find nearby doctor', style: TextStyle(fontFamily: 'InterTight', fontSize: 12, color: CareSyncColors.accentMuted))),
              Icon(Icons.my_location, size: 16, color: CareSyncColors.accentMuted),
            ]),
          ),
        ],
      ),
    );
  }
}

class _DoseHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CareSyncCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: const [
              _SectionLabel('NEXT DOSE'),
              Spacer(),
              _TimePill(label: '9:00 AM'),
            ]),
            const SizedBox(height: 14),
            Row(
              children: [
                const _MedIcon(),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Vitamin D3', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 16, color: CareSyncColors.ink)),
                    SizedBox(height: 2),
                    Text('1 capsule · After breakfast', style: TextStyle(fontFamily: 'InterTight', fontSize: 11, color: CareSyncColors.inkMuted)),
                  ]),
                ),
                const _ProgressRing(label: '2/3'),
              ],
            ),
            const SizedBox(height: 16),
            CareSyncButton(label: 'Mark as taken', expanded: true, onPressed: () {}),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
              Text('Snooze 15 min', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
              SizedBox(width: 18),
              Text('Skip dose', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
            ]),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const items = ['Add medicine', 'Upload record', 'Find care'];
    const icons = [Icons.add, Icons.upload_file_outlined, Icons.search];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(child: _QuickPill(icon: icons[i], label: items[i])),
          if (i != items.length - 1) const SizedBox(width: 10),
        ],
      ]),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: CareSyncColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: CareSyncColors.accentPale)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 15, color: CareSyncColors.ink),
        const SizedBox(width: 6),
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w600, fontSize: 10.5, color: CareSyncColors.ink))),
      ]),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CareSyncCard(
        child: Row(children: [
          Container(
            width: 40, height: 44, alignment: Alignment.center,
            decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(12)),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('DEC', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 8.5, color: CareSyncColors.inkMuted)),
              Text('3', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 15, color: CareSyncColors.ink)),
            ]),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Appointment reminder', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12, color: CareSyncColors.ink)),
            SizedBox(height: 2),
            Text('Dr. Maya Chen · 10:30 AM', style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted)),
          ])),
          const Icon(Icons.chevron_right, size: 18, color: CareSyncColors.inkMuted),
        ]),
      ),
    );
  }
}

class _Vault extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const stats = [('5', 'Documents'), ('5', 'Medicines'), ('5', 'Reminders')];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [Text('Medical vault', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 13, color: CareSyncColors.ink)), Spacer(), Text('View all', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted))]),
          const SizedBox(height: 12),
          Row(children: [
            for (final s in stats)
              Expanded(child: Column(children: [
                Text(s.$1, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 18, color: CareSyncColors.ink)),
                const SizedBox(height: 2),
                Text(s.$2, style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
              ])),
          ]),
        ]),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CareSyncCard(
        child: Row(children: [
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('This week', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink)),
            SizedBox(height: 2),
            Text('6 of 7 doses taken', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
          ]),
          const Spacer(),
          for (final d in days)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Column(children: [
              Text(d, style: const TextStyle(fontFamily: 'InterTight', fontSize: 8.5, color: CareSyncColors.inkMuted)),
              const SizedBox(height: 4),
              Container(width: 18, height: 18, decoration: BoxDecoration(shape: BoxShape.circle, color: CareSyncColors.pale)),
            ])),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.light = false});
  final String label;
  final bool light;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: CareSyncColors.inkDeep, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 10, color: Colors.white)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1, color: CareSyncColors.accent));
}

class _TimePill extends StatelessWidget {
  const _TimePill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 10, color: CareSyncColors.ink)),
      );
}

class _MedIcon extends StatelessWidget {
  const _MedIcon();
  @override
  Widget build(BuildContext context) => Container(
        width: 44, height: 44, alignment: Alignment.center,
        decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.medication_outlined, size: 20, color: CareSyncColors.ink),
      );
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 46, height: 46,
        child: Stack(alignment: Alignment.center, children: [
          CircularProgressIndicator(value: 2 / 3, strokeWidth: 4, backgroundColor: CareSyncColors.accentPale, valueColor: const AlwaysStoppedAnimation(CareSyncColors.ink)),
          Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 10, color: CareSyncColors.ink)),
        ]),
      );
}
