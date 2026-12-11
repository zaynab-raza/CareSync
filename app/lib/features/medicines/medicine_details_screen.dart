import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../data/care_sync_store.dart';
import 'medicine_form.dart';

/// Member 2: real details, dose log and edit/delete for one medicine.
class MedicineDetailsScreen extends StatelessWidget {
  const MedicineDetailsScreen({
    super.key,
    required this.store,
    required this.medicineId,
    this.navIndex = 1,
    this.onNavTap,
  });

  final CareSyncStore store;
  final String medicineId;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        Medicine? medicine;
        for (final m in store.medicines) {
          if (m.id == medicineId) medicine = m;
        }

        return Scaffold(
          appBar: CareSyncHeader(
            title: 'Medicine details',
            titleSize: 18,
            leading: CareSyncIconButton(
              icon: Icons.arrow_back_ios_new,
              tooltip: 'Back',
              onPressed: () => Navigator.maybePop(context),
            ),
            trailing: medicine == null
                ? null
                : CareSyncIconButton(
                    icon: Icons.more_horiz,
                    tooltip: 'More',
                    onPressed: () => _showActions(context, medicine!),
                  ),
          ),
          body: medicine == null
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(CareSyncSpacing.page),
                    child: Text(
                      'This medicine was removed.',
                      style: CareSyncTypography.body,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(CareSyncSpacing.page),
                  children: [
                    _Hero(medicine: medicine),
                    const SizedBox(height: CareSyncSpacing.section),
                    _Doses(store: store, medicine: medicine),
                    const SizedBox(height: CareSyncSpacing.section),
                    _Details(medicine: medicine),
                    const SizedBox(height: CareSyncSpacing.section),
                    CareSyncButton(
                      label: 'Edit medicine',
                      expanded: true,
                      onPressed: () async {
                        final updated = await MedicineFormDialog.show(context, medicine: medicine);
                        if (updated != null) store.updateMedicine(updated);
                      },
                    ),
                  ],
                ),
          bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
        );
      },
    );
  }

  void _showActions(BuildContext context, Medicine medicine) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit medicine'),
            onTap: () async {
              Navigator.pop(context);
              final updated = await MedicineFormDialog.show(context, medicine: medicine);
              if (updated != null) store.updateMedicine(updated);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Delete medicine', style: TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.pop(context);
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete medicine?'),
                  content: Text('Remove ${medicine.name} and its dose history?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                store.deleteMedicine(medicine.id);
                if (context.mounted) Navigator.maybePop(context);
              }
            },
          ),
        ]),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(CareSyncSpacing.xl),
        decoration: BoxDecoration(
          gradient: CareSyncGradients.darkHeader,
          borderRadius: BorderRadius.circular(CareSyncRadius.hero),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            medicine.name,
            style: CareSyncTypography.titleLarge.copyWith(color: CareSyncColors.surface),
          ),
          const SizedBox(height: CareSyncSpacing.xs),
          Text(
            [
              medicine.strength,
              medicine.form,
              if (medicine.remaining > 0) '${medicine.remaining} left',
            ].where((s) => s.isNotEmpty).join(' · '),
            style: CareSyncTypography.body.copyWith(color: CareSyncColors.accentMuted),
          ),
          const SizedBox(height: CareSyncSpacing.lg),
          Row(children: [
            _Stat(label: 'DOSAGE', value: medicine.dosage),
            const SizedBox(width: CareSyncSpacing.sm),
            _Stat(
              label: 'SCHEDULE',
              value: medicine.scheduleMinutes.isEmpty
                  ? 'As needed'
                  : '${medicine.scheduleMinutes.length}x daily',
            ),
            const SizedBox(width: CareSyncSpacing.sm),
            _Stat(label: 'STATUS', value: medicine.active ? 'Active' : 'Paused'),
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
          padding: const EdgeInsets.all(CareSyncSpacing.sm),
          decoration: BoxDecoration(
            color: CareSyncColors.inkDeep,
            borderRadius: BorderRadius.circular(CareSyncRadius.md),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: CareSyncTypography.eyebrow),
            const SizedBox(height: CareSyncSpacing.xs),
            Text(value,
                style: CareSyncTypography.titleSmall.copyWith(
                  fontSize: 11.5,
                  color: CareSyncColors.surface,
                )),
          ]),
        ),
      );
}

class _Doses extends StatelessWidget {
  const _Doses({required this.store, required this.medicine});

  final CareSyncStore store;
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final doses = medicine.doses
        .where((d) => d.time.isAfter(today) && d.time.isBefore(today.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => a.time.compareTo(b.time));

    return CareSyncCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text("Today's doses", style: CareSyncTypography.titleMedium),
          const Spacer(),
          Text('${doses.length}', style: CareSyncTypography.labelSmall),
        ]),
        if (doses.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: CareSyncSpacing.lg),
            child: Text('No scheduled doses for today.', style: CareSyncTypography.body),
          )
        else
          for (final dose in doses) ...[
            const SizedBox(height: CareSyncSpacing.md),
            Row(children: [
              SizedBox(
                width: 58,
                child: Text(
                  formatDoseTime(dose.time.hour * 60 + dose.time.minute),
                  style: CareSyncTypography.titleSmall.copyWith(fontSize: 10),
                ),
              ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(medicine.dosage, style: CareSyncTypography.label),
                  Text(medicine.instructions, style: CareSyncTypography.caption),
                ]),
              ),
              _StatusButton(store: store, medicine: medicine, dose: dose),
            ]),
          ],
      ]),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({required this.store, required this.medicine, required this.dose});

  final CareSyncStore store;
  final Medicine medicine;
  final DoseEntry dose;

  @override
  Widget build(BuildContext context) {
    if (dose.status == DoseStatus.taken) {
      return const Icon(Icons.check_circle, size: 20, color: CareSyncColors.success);
    }
    return SizedBox(
      width: 34,
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: 'Mark as taken',
        icon: const Icon(Icons.check_circle_outline, size: 20, color: CareSyncColors.ink),
        onPressed: () => store.setDoseStatus(medicine.id, dose.id, DoseStatus.taken),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Details', style: CareSyncTypography.titleMedium),
          const SizedBox(height: CareSyncSpacing.sm),
          if (medicine.instructions.isNotEmpty)
            Text('Instructions: ${medicine.instructions}', style: CareSyncTypography.body),
          if (medicine.prescriber.isNotEmpty) ...[
            const SizedBox(height: CareSyncSpacing.xs),
            Text('Prescriber: ${medicine.prescriber}', style: CareSyncTypography.body),
          ],
          if (medicine.expiry != null) ...[
            const SizedBox(height: CareSyncSpacing.xs),
            Text(
              'Expires ${medicine.expiry!.day}/${medicine.expiry!.month}/${medicine.expiry!.year}',
              style: CareSyncTypography.body,
            ),
          ],
          const SizedBox(height: CareSyncSpacing.xs),
          Text(
            'Reminders: ${medicine.remindersEnabled ? 'on' : 'off'}',
            style: CareSyncTypography.body,
          ),
        ]),
      );
}
