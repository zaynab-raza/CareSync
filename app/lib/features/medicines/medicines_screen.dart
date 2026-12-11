import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../data/care_sync_store.dart';
import 'medicine_form.dart';

/// Member 2: real medicine list, dose tracking, adherence and expiry.
class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({
    super.key,
    required this.store,
    this.navIndex = 1,
    this.onNavTap,
  });

  final CareSyncStore store;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  String _filter = 'All';
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addMedicine() async {
    final medicine = await MedicineFormDialog.show(context);
    if (medicine != null) widget.store.addMedicine(medicine);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final query = _search.text.trim().toLowerCase();
        final visible = store.medicines.where((m) {
          final matchesSearch = query.isEmpty ||
              m.name.toLowerCase().contains(query) ||
              m.instructions.toLowerCase().contains(query);
          final matchesFilter = switch (_filter) {
            'Today' => m.scheduleMinutes.isNotEmpty,
            'Active' => m.active,
            'Expired' => m.expiry != null && m.expiry!.isBefore(DateTime.now()),
            _ => true,
          };
          return matchesSearch && matchesFilter;
        }).toList();

        return Scaffold(
          appBar: CareSyncHeader(
            title: 'Medicines',
            trailing: CareSyncIconButton(
              icon: Icons.add,
              filled: true,
              tooltip: 'Add medicine',
              onPressed: _addMedicine,
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(CareSyncSpacing.page),
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search medicines',
                  hintStyle: CareSyncTypography.body,
                  prefixIcon: const Icon(Icons.search, size: 18, color: CareSyncColors.inkMuted),
                  filled: true,
                  fillColor: CareSyncColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(CareSyncRadius.md),
                    borderSide: BorderSide.none,
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: CareSyncSpacing.sm),
              const SizedBox(height: CareSyncSpacing.sm),
              Wrap(
                spacing: CareSyncSpacing.sm,
                children: [
                  for (final filter in ['All', 'Today', 'Active', 'Expired'])
                    Padding(
                      padding: const EdgeInsets.only(bottom: CareSyncSpacing.xs),
                      child: CareSyncChip(
                        label: filter,
                        active: _filter == filter,
                        onTap: () => setState(() => _filter = filter),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: CareSyncSpacing.section),
              _TodayDoses(store: store),
              const SizedBox(height: CareSyncSpacing.section),
              _Adherence(store: store),
              if (store.expiringMedicines.isNotEmpty) ...[
                const SizedBox(height: CareSyncSpacing.section),
                _Expiry(store: store),
              ],
              const SizedBox(height: CareSyncSpacing.section),
              _AllMedicines(store: store, medicines: visible),
              const SizedBox(height: CareSyncSpacing.section),
              _Shortcuts(store: store),
            ],
          ),
          bottomNavigationBar: CareSyncNavBar(currentIndex: widget.navIndex, onTap: widget.onNavTap),
        );
      },
    );
  }
}

class _TodayDoses extends StatelessWidget {
  const _TodayDoses({required this.store});

  final CareSyncStore store;

  @override
  Widget build(BuildContext context) {
    final doses = store.todaysDoses;
    return CareSyncCard.raised(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text("Today's schedule", style: CareSyncTypography.titleMedium),
          const Spacer(),
          Text(
            doses.isEmpty ? 'No doses' : '${doses.length} scheduled',
            style: CareSyncTypography.labelSmall,
          ),
        ]),
        if (doses.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: CareSyncSpacing.lg),
            child: Text(
              'Add a medicine with schedule times to see today’s doses here.',
              style: CareSyncTypography.body,
            ),
          )
        else
          for (final dose in doses) ...[
            const SizedBox(height: CareSyncSpacing.md),
            _DoseRow(store: store, dose: dose),
          ],
      ]),
    );
  }
}

class _DoseRow extends StatelessWidget {
  const _DoseRow({required this.store, required this.dose});

  final CareSyncStore store;
  final DoseEntry dose;

  @override
  Widget build(BuildContext context) {
    final medicine = store.medicineFor(dose);
    return Row(children: [
      SizedBox(
        width: 58,
        child: Text(formatDoseTime(dose.time.hour * 60 + dose.time.minute),
            style: CareSyncTypography.titleSmall.copyWith(fontSize: 10)),
      ),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(medicine?.name ?? 'Medicine', style: CareSyncTypography.label),
          Text(
            '${medicine?.dosage ?? ''} · ${dose.status.label}',
            style: CareSyncTypography.caption,
          ),
        ]),
      ),
      if (dose.status != DoseStatus.taken)
        IconButton(
          tooltip: 'Taken',
          icon: const Icon(Icons.check_circle_outline, size: 18),
          color: CareSyncColors.ink,
          onPressed: () => store.setDoseStatus(medicine!.id, dose.id, DoseStatus.taken),
        ),
      if (dose.status != DoseStatus.skipped && dose.status != DoseStatus.taken)
        IconButton(
          tooltip: 'Skip',
          icon: const Icon(Icons.cancel_outlined, size: 18),
          color: CareSyncColors.inkMuted,
          onPressed: () => store.setDoseStatus(medicine!.id, dose.id, DoseStatus.skipped),
        ),
      if (dose.status != DoseStatus.snoozed && dose.status != DoseStatus.taken)
        IconButton(
          tooltip: 'Snooze 15 min',
          icon: const Icon(Icons.snooze, size: 18),
          color: CareSyncColors.inkMuted,
          onPressed: () => store.setDoseStatus(medicine!.id, dose.id, DoseStatus.snoozed),
        ),
      if (dose.status == DoseStatus.taken)
        const Icon(Icons.check_circle, size: 18, color: CareSyncColors.success),
    ]);
  }
}

class _Adherence extends StatelessWidget {
  const _Adherence({required this.store});

  final CareSyncStore store;

  @override
  Widget build(BuildContext context) {
    final percent = (store.adherence7Days * 100).round();
    return CareSyncCard(
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('7-day adherence', style: CareSyncTypography.titleSmall),
            const SizedBox(height: CareSyncSpacing.xs),
            Text('$percent% of scheduled doses taken', style: CareSyncTypography.caption),
          ]),
        ),
        Text('$percent%', style: CareSyncTypography.titleLarge.copyWith(color: CareSyncColors.success)),
      ]),
    );
  }
}

class _Expiry extends StatelessWidget {
  const _Expiry({required this.store});

  final CareSyncStore store;

  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Expiry alerts', style: CareSyncTypography.titleSmall),
          const SizedBox(height: CareSyncSpacing.sm),
          for (final m in store.expiringMedicines) ...[
            Text(
              '${m.name} · ${_daysLeft(m.expiry!)}',
              style: CareSyncTypography.labelSmall,
            ),
            const SizedBox(height: CareSyncSpacing.xs),
          ],
        ]),
      );

  String _daysLeft(DateTime expiry) {
    final days = expiry.difference(DateTime.now()).inDays;
    return days < 0 ? 'expired' : '$days days left';
  }
}

class _AllMedicines extends StatelessWidget {
  const _AllMedicines({required this.store, required this.medicines});

  final CareSyncStore store;
  final List<Medicine> medicines;

  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('All medicines', style: CareSyncTypography.titleMedium),
            const Spacer(),
            Text('${medicines.length}', style: CareSyncTypography.labelSmall),
          ]),
          if (medicines.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CareSyncSpacing.lg),
              child: Text('No medicines yet. Tap + to add one.', style: CareSyncTypography.body),
            )
          else
            for (final m in medicines) ...[
              const SizedBox(height: CareSyncSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(m.name, style: CareSyncTypography.label),
                subtitle: Text(
                  [m.dosage, m.instructions].where((s) => s.isNotEmpty).join(' · '),
                  style: CareSyncTypography.caption,
                ),
                trailing: const Icon(Icons.chevron_right, size: 18, color: CareSyncColors.inkMuted),
                onTap: () => Navigator.of(context).pushNamed('/medicines/details', arguments: m.id),
              ),
            ],
        ]),
      );
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.store});

  final CareSyncStore store;

  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('More', style: CareSyncTypography.titleMedium),
          const SizedBox(height: CareSyncSpacing.sm),
          _link(context, Icons.notifications_none, 'Reminders', '/reminders'),
          _link(context, Icons.health_and_safety_outlined, 'Emergency card', '/emergency'),
          _link(context, Icons.monitor_heart_outlined, 'Health log', '/health-log'),
        ]),
      );

  Widget _link(BuildContext context, IconData icon, String label, String route) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, size: 20, color: CareSyncColors.ink),
        title: Text(label, style: CareSyncTypography.label),
        trailing: const Icon(Icons.chevron_right, size: 18, color: CareSyncColors.inkMuted),
        onTap: () => Navigator.of(context).pushNamed(route),
      );
}
