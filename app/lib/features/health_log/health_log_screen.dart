import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../data/care_sync_store.dart';

/// Member 2: optional personal health log — manual readings, no interpretation.
class HealthLogScreen extends StatelessWidget {
  const HealthLogScreen({super.key, required this.store, this.navIndex = 1, this.onNavTap});

  final CareSyncStore store;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  static const types = ['Blood pressure', 'Temperature', 'Weight', 'Glucose'];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Scaffold(
        appBar: CareSyncHeader(
          title: 'Health log',
          leading: CareSyncIconButton(
            icon: Icons.arrow_back_ios_new,
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
          ),
          trailing: CareSyncIconButton(
            icon: Icons.add,
            filled: true,
            tooltip: 'Add reading',
            onPressed: () => _add(context),
          ),
        ),
        body: store.healthEntries.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(CareSyncSpacing.page),
                  child: Text(
                    'No readings yet. Tap + to record one.',
                    style: CareSyncTypography.body,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(CareSyncSpacing.page),
                children: [
                  for (final entry in store.healthEntries) ...[
                    CareSyncCard(
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(entry.type, style: CareSyncTypography.titleSmall.copyWith(color: CareSyncColors.success)),
                            const SizedBox(height: CareSyncSpacing.xs),
                            Text(
                              '${entry.value}${entry.note.isEmpty ? '' : ' · ${entry.note}'}',
                              style: CareSyncTypography.body,
                            ),
                            const SizedBox(height: CareSyncSpacing.xs),
                            Text(
                              '${entry.at.day}/${entry.at.month}/${entry.at.year} '
                              '${formatDoseTime(entry.at.hour * 60 + entry.at.minute)}',
                              style: CareSyncTypography.caption,
                            ),
                          ]),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline, size: 18, color: CareSyncColors.inkMuted),
                          onPressed: () => store.deleteHealthEntry(entry.id),
                        ),
                      ]),
                    ),
                    const SizedBox(height: CareSyncSpacing.md),
                  ],
                ],
              ),
        bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    String type = types.first;
    final value = TextEditingController();
    final note = TextEditingController();

    final created = await showDialog<HealthEntry>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add reading'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [for (final t in types) DropdownMenuItem(value: t, child: Text(t))],
              onChanged: (v) => setState(() => type = v ?? types.first),
            ),
            const SizedBox(height: CareSyncSpacing.sm),
            TextField(
              controller: value,
              decoration: const InputDecoration(labelText: 'Value', border: OutlineInputBorder()),
            ),
            const SizedBox(height: CareSyncSpacing.sm),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: 'Note (optional)', border: OutlineInputBorder()),
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (value.text.trim().isEmpty) return;
                Navigator.pop(
                  context,
                  HealthEntry(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    type: type,
                    value: value.text.trim(),
                    note: note.text.trim(),
                    at: DateTime.now(),
                  ),
                );
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (created != null) store.addHealthEntry(created);
  }
}
