import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../data/care_sync_store.dart';

/// Member 2: saved information for a chosen medicine (no invented drug data).
class MedicineInfoScreen extends StatelessWidget {
  const MedicineInfoScreen({
    super.key,
    required this.store,
    this.medicineId,
    this.navIndex = 1,
    this.onNavTap,
  });

  final CareSyncStore store;
  final String? medicineId;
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
        if (medicineId == null && store.medicines.isNotEmpty) medicine = store.medicines.first;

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
          body: medicine == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(CareSyncSpacing.page),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('No medicines saved yet.', style: CareSyncTypography.body),
                      const SizedBox(height: CareSyncSpacing.md),
                      CareSyncButton(
                        label: 'Add medicine',
                        onPressed: () => Navigator.of(context).pushNamed('/medicines'),
                      ),
                    ]),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(CareSyncSpacing.page),
                  children: [
                    if (store.medicines.length > 1)
                      SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final m in store.medicines)
                              Padding(
                                padding: const EdgeInsets.only(right: CareSyncSpacing.xs),
                                child: CareSyncChip(
                                  label: m.name,
                                  active: m.id == medicine.id,
                                  onTap: () => Navigator.of(context).pushReplacementNamed(
                                    '/medicine-info',
                                    arguments: m.id,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (store.medicines.length > 1)
                      const SizedBox(height: CareSyncSpacing.md),
                    _Section(title: 'Dosage', body: medicine.dosage.isEmpty ? 'Not recorded' : medicine.dosage),
                    const SizedBox(height: CareSyncSpacing.md),
                    _Section(
                      title: 'Instructions',
                      body: medicine.instructions.isEmpty ? 'Not recorded' : medicine.instructions,
                    ),
                    const SizedBox(height: CareSyncSpacing.md),
                    _Section(
                      title: 'Schedule',
                      body: medicine.scheduleMinutes.isEmpty
                          ? 'As needed'
                          : medicine.scheduleMinutes.map(formatDoseTime).join(' · '),
                    ),
                    const SizedBox(height: CareSyncSpacing.md),
                    _Section(
                      title: 'Supply',
                      body: medicine.remaining > 0 ? '${medicine.remaining} remaining' : 'Not recorded',
                    ),
                    const SizedBox(height: CareSyncSpacing.section),
                    CareSyncButton(
                      label: 'Open details',
                      expanded: true,
                      onPressed: () => Navigator.of(context)
                          .pushNamed('/medicines/details', arguments: medicine!.id),
                    ),
                  ],
                ),
          bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
        );
      },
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
          Text(title, style: CareSyncTypography.titleSmall),
          const SizedBox(height: CareSyncSpacing.xs),
          Text(body, style: CareSyncTypography.body),
        ]),
      );
}
