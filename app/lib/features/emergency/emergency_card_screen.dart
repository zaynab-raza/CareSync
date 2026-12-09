import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot "Emergency card". Member 2 (docs/WORK_DIVISION.md).
///
/// NOTE: a safety/UX point from the design review — "Penicillin · Severe
/// reaction" should be the loudest element. Wire critical severity to a real
/// highlight colour once the token system lands.
class EmergencyCardScreen extends StatelessWidget {
  const EmergencyCardScreen({super.key, this.navIndex = 0, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareSyncHeader(
        title: 'Emergency card',
        titleSize: 18,
        leading: CareSyncIconButton(
          icon: Icons.arrow_back_ios_new,
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        trailing: CareSyncIconButton(icon: Icons.share, tooltip: 'Share', onPressed: () {}),
      ),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          _IdCard(),
          const SizedBox(height: CareSyncSpacing.section),
          Row(children: const [Expanded(child: _Crit(label: 'ALLERGIES', title: 'Penicillin', subtitle: 'Severe reaction')), SizedBox(width: 12), Expanded(child: _Crit(label: 'CONDITIONS', title: 'Asthma', subtitle: 'Managed · Inhaler'))]),
          const SizedBox(height: CareSyncSpacing.section),
          _Meds(),
          const SizedBox(height: CareSyncSpacing.section),
          _Contacts(),
          const SizedBox(height: CareSyncSpacing.section),
          _Qr(),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}

class _IdCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(color: CareSyncColors.ink, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('EMERGENCY HEALTH CARD', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1, color: CareSyncColors.accent)),
          const SizedBox(height: 12),
          const Text('Your Name', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
          const SizedBox(height: 2),
          const Text('DOB 14 Mar 1992 · ID CS-2841', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w500, fontSize: 10, color: CareSyncColors.accentMuted)),
          const SizedBox(height: 14),
          Row(children: const [_Stat(label: 'BLOOD', value: 'O+'), SizedBox(width: 10), _Stat(label: 'HEIGHT', value: '172 cm'), SizedBox(width: 10), _Stat(label: 'WEIGHT', value: '68 kg')]),
          const SizedBox(height: 12),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          Row(children: const [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Meridian Health', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 10.5, color: Colors.white)),
              Text('Policy MH-88421 · Active', style: TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.accentMuted)),
            ])),
            Text('Active', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 8.5, color: CareSyncColors.pale)),
          ]),
        ]),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(8), alignment: Alignment.center,
          decoration: BoxDecoration(color: CareSyncColors.inkDeep, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            Text(label, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8, color: CareSyncColors.accent)),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white)),
          ]),
        ),
      );
}

class _Crit extends StatelessWidget {
  const _Crit({required this.label, required this.title, required this.subtitle});
  final String label;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8, letterSpacing: 0.5, color: CareSyncColors.inkMuted)),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 13, color: CareSyncColors.ink)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
        ]),
      );
}

class _Meds extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const meds = [('Vitamin D3', '1000 IU · Daily'), ('Omega-3', '1 softgel · Daily'), ('Salbutamol inhaler', '2 puffs · As needed')];
    return CareSyncCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [Text('Current medications', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)), Spacer(), Text('3', style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted))]),
        const SizedBox(height: 10),
        for (final m in meds) ...[
          Text(m.$1, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 11.5, color: CareSyncColors.ink)),
          const SizedBox(height: 2),
          Text(m.$2, style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
          const SizedBox(height: 8),
        ],
      ]),
    );
  }
}

class _Contacts extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const contacts = [('AT', 'Aiko Tanaka', 'Partner · +81 90 1234 5678'), ('DR', 'Daniel Reyes', 'Brother · +1 415 555 0182')];
    return CareSyncCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [Text('Emergency contacts', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)), Spacer(), Text('2', style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted))]),
        const SizedBox(height: 10),
        for (final c in contacts) ...[
          Row(children: [
            Container(width: 30, height: 30, alignment: Alignment.center, decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(15)), child: Text(c.$1, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 10.5, color: CareSyncColors.ink))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.$2, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 11.5, color: CareSyncColors.ink)),
              Text(c.$3, style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
            ])),
            const Icon(Icons.call_outlined, size: 16, color: CareSyncColors.ink),
          ]),
          const SizedBox(height: 8),
        ],
      ]),
    );
  }
}

class _Qr extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Row(children: [
          Container(width: 56, height: 56, alignment: Alignment.center, decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.qr_code, size: 28, color: CareSyncColors.ink)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Scan for full record', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12, color: CareSyncColors.ink)),
            SizedBox(height: 2),
            Text('Works offline · Updated today', style: TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
          ])),
        ]),
      );
}
