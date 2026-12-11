import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../data/care_sync_store.dart';

/// Member 2: real medicine reminders plus custom one-off reminders.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({
    super.key,
    required this.store,
    this.navIndex = 1,
    this.onNavTap,
  });

  final CareSyncStore store;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final medicines = store.medicines.where((m) => m.scheduleMinutes.isNotEmpty).toList();
        final activeCount = medicines.where((m) => m.remindersEnabled).length;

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
              onPressed: () => _addReminder(context),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(CareSyncSpacing.page),
            children: [
              CareSyncCard.raised(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('TODAY', style: CareSyncTypography.eyebrow),
                  const SizedBox(height: CareSyncSpacing.sm),
                  Text('$activeCount medicine reminders', style: CareSyncTypography.titleLarge),
                  const SizedBox(height: CareSyncSpacing.xs),
                  Text(
                    '${store.reminders.where((r) => !r.done).length} other reminders pending',
                    style: CareSyncTypography.body,
                  ),
                ]),
              ),
              const SizedBox(height: CareSyncSpacing.section),
              _MedicineReminders(store: store, medicines: medicines),
              const SizedBox(height: CareSyncSpacing.section),
              _CustomReminders(store: store),
            ],
          ),
          bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
        );
      },
    );
  }

  Future<void> _addReminder(BuildContext context) async {
    final controller = TextEditingController();
    final note = TextEditingController();
    final now = DateTime.now();
    DateTime due = DateTime(now.year, now.month, now.day + 1, 9);

    final created = await showDialog<CustomReminder>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add reminder'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
            ),
            const SizedBox(height: CareSyncSpacing.sm),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: 'Note (optional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: CareSyncSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Due ${due.day}/${due.month}/${due.year} ${formatDoseTime(due.hour * 60 + due.minute)}',
                style: CareSyncTypography.label,
              ),
              trailing: const Icon(Icons.event, size: 18),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: due,
                  firstDate: DateTime.now().subtract(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (date == null || !context.mounted) return;
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: due.hour, minute: due.minute),
                );
                if (time == null || !context.mounted) return;
                setState(() => due = DateTime(date.year, date.month, date.day, time.hour, time.minute));
              },
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) return;
                Navigator.pop(
                  context,
                  CustomReminder(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: controller.text.trim(),
                    note: note.text.trim(),
                    due: due,
                  ),
                );
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (created != null) store.addReminder(created);
  }
}

class _MedicineReminders extends StatelessWidget {
  const _MedicineReminders({required this.store, required this.medicines});

  final CareSyncStore store;
  final List<Medicine> medicines;

  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Medicine reminders', style: CareSyncTypography.titleMedium),
          if (medicines.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CareSyncSpacing.lg),
              child: Text('Add a medicine with schedule times to get reminders.', style: CareSyncTypography.body),
            )
          else
            for (final m in medicines) ...[
              const SizedBox(height: CareSyncSpacing.md),
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.name, style: CareSyncTypography.label),
                    Text(
                      m.scheduleMinutes.map(formatDoseTime).join(' · '),
                      style: CareSyncTypography.caption,
                    ),
                  ]),
                ),
                Switch(
                  value: m.remindersEnabled,
                  onChanged: (value) => store.updateMedicine(
                    m.copyWith(remindersEnabled: value),
                  ),
                ),
              ]),
            ],
        ]),
      );
}

class _CustomReminders extends StatelessWidget {
  const _CustomReminders({required this.store});

  final CareSyncStore store;

  @override
  Widget build(BuildContext context) {
    final pending = store.reminders.where((r) => !r.done).toList()
      ..sort((a, b) => a.due.compareTo(b.due));
    final done = store.reminders.where((r) => r.done).toList();

    return CareSyncCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Other reminders', style: CareSyncTypography.titleMedium),
        if (store.reminders.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: CareSyncSpacing.lg),
            child: Text('No custom reminders yet.', style: CareSyncTypography.body),
          )
        else ...[
          for (final r in pending) ...[
            const SizedBox(height: CareSyncSpacing.md),
            _ReminderRow(store: store, reminder: r),
          ],
          for (final r in done) ...[
            const SizedBox(height: CareSyncSpacing.md),
            _ReminderRow(store: store, reminder: r),
          ],
        ],
      ]),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.store, required this.reminder});

  final CareSyncStore store;
  final CustomReminder reminder;

  @override
  Widget build(BuildContext context) => Row(children: [
        Checkbox(
          value: reminder.done,
          onChanged: (_) => store.toggleReminder(reminder.id),
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              reminder.title,
              style: reminder.done
                  ? CareSyncTypography.caption.copyWith(
                      decoration: TextDecoration.lineThrough)
                  : CareSyncTypography.label,
            ),
            Text(
              '${reminder.due.day}/${reminder.due.month}/${reminder.due.year}'
              '${reminder.note.isEmpty ? '' : ' · ${reminder.note}'}',
              style: CareSyncTypography.caption,
            ),
          ]),
        ),
        IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline, size: 18, color: CareSyncColors.inkMuted),
          onPressed: () => store.deleteReminder(reminder.id),
        ),
      ]);
}
