import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../data/care_sync_store.dart';

/// Penpot "Home" (390x950). Member 2 dose data is live; other cards are
/// Member 1 / shared placeholders and are intentionally left untouched.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, this.navIndex = 0, this.onNavTap});

  final CareSyncStore store;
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
                  _DoseHero(store: store),
                  const SizedBox(height: 29),
                  _QuickActions(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _AppointmentRow(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _Vault(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _WeekCard(store: store),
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            CareSyncColors.headerDarkStart,
            CareSyncColors.headerDarkMid,
            CareSyncColors.headerDarkEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu, size: 22, color: Colors.white),
              const SizedBox(width: 11),
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: CareSyncColors.pale, shape: BoxShape.circle),
                child: const Icon(Icons.add, size: 16, color: CareSyncColors.ink),
              ),
              const SizedBox(width: 11),
              const Text('CareSync', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 19, color: Colors.white)),
              const Spacer(),
              _Chip(label: 'Health Card', light: true),
            ],
          ),
          const SizedBox(height: 18),
          const Text('WEDNESDAY, 2 DECEMBER', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1.2, color: CareSyncColors.accent)),
          const SizedBox(height: 7),
          const Text('Good morning, User', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 28, color: Colors.white)),
          const SizedBox(height: 10),
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 17),
            decoration: BoxDecoration(color: CareSyncColors.surface, borderRadius: BorderRadius.circular(999)),
            child: Row(children: const [
              Icon(Icons.search, size: 16, color: CareSyncColors.inkFaint),
              SizedBox(width: 11),
              Expanded(child: Text('Find nearby doctor', style: TextStyle(fontFamily: 'InterTight', fontSize: 12.5, color: CareSyncColors.inkFaint))),
              SizedBox(width: 6),
              SizedBox(
                width: 28,
                height: 28,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: CareSyncColors.pale, shape: BoxShape.circle),
                  child: Icon(Icons.my_location, size: 14, color: CareSyncColors.ink),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _DoseHero extends StatelessWidget {
  const _DoseHero({required this.store});

  final CareSyncStore store;

  @override
  Widget build(BuildContext context) {
    final doses = store.todaysDoses;
    final pending = doses.where((d) => d.status == DoseStatus.pending).toList();
    final dose = pending.isEmpty ? (doses.isEmpty ? null : doses.first) : pending.first;
    final medicine = dose == null ? null : store.medicineFor(dose);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      // Penpot: hero starts at y234 while the 260px header ends at y260.
      // CareSyncCard applies its margin as Padding, which cannot be negative,
      // so the overlap is expressed as a translate instead.
      child: Transform.translate(
        offset: const Offset(0, -26),
        child: CareSyncCard.hero(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const _SectionLabel('NEXT DOSE'),
              const Spacer(),
              if (dose != null)
                _TimePill(label: formatDoseTime(dose.time.hour * 60 + dose.time.minute)),
            ]),
            const SizedBox(height: 20),
            if (dose == null || medicine == null)
              const Text(
                'No doses scheduled. Add a medicine with schedule times to get started.',
                style: TextStyle(fontFamily: 'InterTight', fontSize: 12, color: CareSyncColors.inkMuted),
              )
            else ...[
              Row(children: [
                const _MedIcon(),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(medicine.name,
                        style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 22, color: CareSyncColors.ink)),
                    const SizedBox(height: 4),
                    Text(
                      [medicine.dosage, medicine.instructions].where((s) => s.isNotEmpty).join(' · '),
                      style: const TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted),
                    ),
                  ]),
                ),
                _DoseBadge(label: dose.status.label),
              ]),
              const SizedBox(height: 20),
              if (dose.status != DoseStatus.taken)
                CareSyncButton(
                  label: 'Mark as taken',
                  expanded: true,
                  onPressed: () => store.setDoseStatus(medicine.id, dose.id, DoseStatus.taken),
                ),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                TextButton(
                  onPressed: () => store.setDoseStatus(medicine.id, dose.id, DoseStatus.snoozed),
                  child: const Text('Snooze 15 min'),
                ),
                TextButton(
                  onPressed: () => store.setDoseStatus(medicine.id, dose.id, DoseStatus.skipped),
                  child: const Text('Skip dose'),
                ),
              ]),
            ],
            if (dose == null) ...[
              const SizedBox(height: 16),
              CareSyncButton(
                label: 'Add medicine',
                expanded: true,
                onPressed: () => Navigator.of(context).pushNamed('/medicines'),
              ),
            ],
          ]),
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
        radius: CareSyncRadius.lg,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(children: [
          Container(
            width: 34, height: 38, alignment: Alignment.center,
            decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(10)),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('DEC', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 7, color: CareSyncColors.ink)),
              Text('3', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 14, color: CareSyncColors.ink)),
            ]),
          ),
          const SizedBox(width: 13),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Appointment reminder', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 11.5, color: CareSyncColors.ink)),
            SizedBox(height: 2),
            Text('Dr. Maya Chen · Tomorrow, 10:30', style: TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
          ])),
          const Icon(Icons.chevron_right, size: 14, color: CareSyncColors.inkMuted),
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
  const _WeekCard({required this.store});

  final CareSyncStore store;

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final percent = (store.adherence7Days * 100).round();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CareSyncCard(
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('This week', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink)),
            const SizedBox(height: 2),
            Text('$percent% of doses taken', style: const TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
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
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(color: CareSyncColors.surface, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 9.5, color: CareSyncColors.ink)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1, color: CareSyncColors.inkMuted));
}

class _TimePill extends StatelessWidget {
  const _TimePill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 10, color: CareSyncColors.ink)),
      );
}

class _MedIcon extends StatelessWidget {
  const _MedIcon();
  @override
  Widget build(BuildContext context) => Container(
        width: 40, height: 40, alignment: Alignment.center,
        decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.medication_outlined, size: 20, color: CareSyncColors.ink),
      );
}

class _DoseBadge extends StatelessWidget {
  const _DoseBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [CareSyncColors.badgeStart, CareSyncColors.badgeEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: CareSyncColors.pale),
        ),
        child: Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 14, color: Colors.white)),
      );
}
