import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../models/vault_document.dart';
import '../../models/visit_summary.dart';

/// "Doctor visit summary": prepare for a doctor appointment by noting
/// symptoms, questions and current medicines, and picking which
/// Medical Vault records to bring along. Saved data is restored from
/// [VisitSummaryStore] when the screen is reopened.
class VisitSummaryScreen extends StatefulWidget {
  const VisitSummaryScreen({super.key, this.navIndex = 0, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<VisitSummaryScreen> createState() => _VisitSummaryScreenState();
}

class _VisitSummaryScreenState extends State<VisitSummaryScreen> {
  final TextEditingController _doctorController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _clinicController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _questionsController = TextEditingController();
  final TextEditingController _medicinesController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  /// Picked appointment values (the date/time controllers only
  /// hold their user-friendly display text).
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  /// Vault document ids ticked in "Records to bring".
  final Set<String> _selectedDocumentIds = {};

  @override
  void initState() {
    super.initState();
    // Restore the previously saved summary, if any.
    _applySummary(context.read<VisitSummaryStore>().summary);
    // On Android the summary loads async from SQLite; if that
    // finishes after initState (fast tap after cold start), seed
    // the fields when it completes — unless the user already typed.
    unawaited(_restoreWhenLoaded());
  }

  void _applySummary(VisitSummary summary) {
    _doctorController.text = summary.doctorName;
    _selectedDate = summary.appointmentDate;
    _dateController.text = summary.appointmentDate != null ? _formatDisplayDate(summary.appointmentDate!) : '';
    _selectedTime = _parseTime(summary.appointmentTime);
    _timeController.text = _selectedTime != null ? _formatTimeDisplay(_selectedTime!) : '';
    _clinicController.text = summary.clinic;
    _reasonController.text = summary.reason;
    _symptomsController.text = summary.symptoms;
    _questionsController.text = summary.questions;
    _medicinesController.text = summary.medicines;
    _notesController.text = summary.notes;
    // Keep only ids of documents that still exist in the vault.
    final existingIds = context.read<DocumentStore>().documents.map((d) => d.id).toSet();
    _selectedDocumentIds
      ..clear()
      ..addAll(summary.selectedDocumentIds.where(existingIds.contains));
  }

  Future<void> _restoreWhenLoaded() async {
    await context.read<VisitSummaryStore>().initialization;
    if (!mounted || _hasUserInput) return;
    setState(() => _applySummary(context.read<VisitSummaryStore>().summary));
  }

  bool get _hasUserInput =>
      _selectedDate != null ||
      _selectedTime != null ||
      _selectedDocumentIds.isNotEmpty ||
      _doctorController.text.isNotEmpty ||
      _dateController.text.isNotEmpty ||
      _timeController.text.isNotEmpty ||
      _clinicController.text.isNotEmpty ||
      _reasonController.text.isNotEmpty ||
      _symptomsController.text.isNotEmpty ||
      _questionsController.text.isNotEmpty ||
      _medicinesController.text.isNotEmpty ||
      _notesController.text.isNotEmpty;

  @override
  void dispose() {
    _doctorController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _clinicController.dispose();
    _reasonController.dispose();
    _symptomsController.dispose();
    _questionsController.dispose();
    _medicinesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _toggleDocument(String id, bool selected) {
    setState(() {
      if (selected) {
        _selectedDocumentIds.add(id);
      } else {
        _selectedDocumentIds.remove(id);
      }
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _dateController.text = _formatDisplayDate(picked);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime ?? TimeOfDay.now());
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
      _timeController.text = picked.format(context);
    });
  }

  /// 'HH:mm' (24-hour, zero-padded) for storage, or '' when unset.
  String _formatTime24(TimeOfDay? time) {
    if (time == null) return '';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Parses a stored 'HH:mm' value back into a [TimeOfDay].
  TimeOfDay? _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// '10:30 AM' style display for a [TimeOfDay]. Takes no
  /// BuildContext, so it is safe to call during initState
  /// (unlike [TimeOfDay.format], which registers a Localizations
  /// dependency). Storage stays 'HH:mm'; this is display only.
  String _formatTimeDisplay(TimeOfDay time) {
    final suffix = time.hour >= 12 ? 'PM' : 'AM';
    var hour12 = time.hour % 12;
    if (hour12 == 0) hour12 = 12; // midnight (0) and noon (12)
    return '$hour12:${time.minute.toString().padLeft(2, '0')} $suffix';
  }

  Future<void> _removeAppointment() async {
    final removed = await context.read<VisitSummaryStore>().removeAppointment();
    if (!mounted) return;
    if (!removed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not remove appointment. Please try again.'),
          backgroundColor: CareSyncColors.ink,
        ),
      );
      return;
    }
    setState(() {
      _doctorController.clear();
      _dateController.clear();
      _timeController.clear();
      _clinicController.clear();
      _reasonController.clear();
      _selectedDate = null;
      _selectedTime = null;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Appointment removed'), backgroundColor: CareSyncColors.ink));
  }

  Future<void> _save() async {
    final store = context.read<VisitSummaryStore>();
    // Appointment fields only. Blank appointment input preserves
    // any existing appointment (see VisitSummaryStore.saveAppointment).
    final appointmentSaved = await store.saveAppointment(
      doctorName: _doctorController.text,
      appointmentDate: _selectedDate,
      appointmentTime: _formatTime24(_selectedTime),
      clinic: _clinicController.text,
      reason: _reasonController.text,
    );
    if (!mounted) return;
    if (!appointmentSaved) {
      _showSaveError();
      return;
    }
    // Preparation fields only; the appointment above is untouched.
    final existingIds = context.read<DocumentStore>().documents.map((d) => d.id).toSet();
    final preparationSaved = await store.savePreparation(
      symptoms: _symptomsController.text,
      questions: _questionsController.text,
      medicines: _medicinesController.text,
      notes: _notesController.text,
      // Only persist ids of documents that still exist in the vault.
      selectedDocumentIds: _selectedDocumentIds.where(existingIds.contains).toList(),
    );
    if (!mounted) return;
    if (!preparationSaved) {
      _showSaveError();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Visit summary saved'), backgroundColor: CareSyncColors.ink),
    );
  }

  void _showSaveError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not save visit summary. Please try again.'),
        backgroundColor: CareSyncColors.ink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watched so the remove button appears/disappears with the
    // saved appointment state.
    final savedSummary = context.watch<VisitSummaryStore>().summary;
    return Scaffold(
      appBar: const CareSyncHeader(title: 'Doctor visit summary'),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          _Section(label: 'DOCTOR NAME', child: _Field(controller: _doctorController, hintText: 'Doctor name')),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'APPOINTMENT DATE',
            child: _Field(
              controller: _dateController,
              hintText: 'Select date',
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 16, color: CareSyncColors.inkFaint),
            ),
          ),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'APPOINTMENT TIME',
            child: _Field(
              controller: _timeController,
              hintText: 'Select time',
              readOnly: true,
              onTap: _pickTime,
              suffixIcon: const Icon(Icons.schedule_outlined, size: 16, color: CareSyncColors.inkFaint),
            ),
          ),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'CLINIC / HOSPITAL (OPTIONAL)',
            child: _Field(controller: _clinicController, hintText: 'Clinic or hospital name'),
          ),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'REASON FOR APPOINTMENT (OPTIONAL)',
            child: _Field(controller: _reasonController, hintText: 'Reason for appointment'),
          ),
          if (savedSummary.hasAppointment) ...[
            const SizedBox(height: CareSyncSpacing.section),
            CareSyncButton(
              label: 'Remove appointment',
              variant: CareSyncButtonVariant.outline,
              expanded: true,
              onPressed: _removeAppointment,
            ),
          ],
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'SYMPTOMS & CONCERNS',
            child: _Field(
              controller: _symptomsController,
              hintText: 'Describe your symptoms…',
              multiline: true,
            ),
          ),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'QUESTIONS FOR THE DOCTOR',
            child: _Field(controller: _questionsController, hintText: 'What do you want to ask?', multiline: true),
          ),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'CURRENT MEDICINES',
            child: _Field(controller: _medicinesController, hintText: 'List medicines you are taking…', multiline: true),
          ),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(label: 'RECORDS TO BRING', child: _RecordsList(selectedIds: _selectedDocumentIds, onToggle: _toggleDocument)),
          const SizedBox(height: CareSyncSpacing.section),
          _Section(
            label: 'PERSONAL NOTES',
            child: _Field(controller: _notesController, hintText: 'Anything else to remember…', multiline: true),
          ),
          const SizedBox(height: CareSyncSpacing.section),
          CareSyncButton(label: 'Save summary', expanded: true, onPressed: _save),
          const SizedBox(height: CareSyncSpacing.page),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: widget.navIndex, onTap: widget.onNavTap),
    );
  }
}

/// Eyebrow label + card wrapper used for every section.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'InterTight',
            fontWeight: FontWeight.w700,
            fontSize: 8.5,
            letterSpacing: 1,
            color: CareSyncColors.inkMuted,
          ),
        ),
        const SizedBox(height: 8),
        CareSyncCard(child: child),
      ],
    );
  }
}

/// Borderless text field styled like the other CareSync inputs.
/// Used read-only with [onTap] for the date/time picker fields.
class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hintText,
    this.multiline = false,
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String hintText;
  final bool multiline;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? null : 1,
      keyboardType: multiline ? TextInputType.multiline : TextInputType.text,
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: hintText,
        hintStyle: const TextStyle(fontFamily: 'InterTight', fontSize: 12.5, color: CareSyncColors.inkFaint),
        isDense: true,
        contentPadding: EdgeInsets.zero,
        suffixIcon: suffixIcon,
      ),
      style: const TextStyle(fontFamily: 'InterTight', fontSize: 12.5, color: CareSyncColors.ink),
    );
  }
}

const List<String> _monthAbbr = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> _weekdayAbbr = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// User-friendly date for the picker field, e.g. 'Mon, Dec 3, 2026'.
String _formatDisplayDate(DateTime date) =>
    '${_weekdayAbbr[date.weekday - 1]}, ${_monthAbbr[date.month - 1]} ${date.day}, ${date.year}';

/// Read-only checklist of Medical Vault documents. Selection is
/// kept by the parent screen and persisted into [VisitSummary];
/// the vault itself is never modified here.
class _RecordsList extends StatelessWidget {
  const _RecordsList({required this.selectedIds, required this.onToggle});

  final Set<String> selectedIds;
  final void Function(String id, bool selected) onToggle;

  @override
  Widget build(BuildContext context) {
    return Consumer<DocumentStore>(
      builder: (context, store, _) {
        final documents = store.documents;
        if (documents.isEmpty) {
          return const _EmptyRecords();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final document in documents)
              _DocumentRow(document: document, selected: selectedIds.contains(document.id), onToggle: onToggle),
            const SizedBox(height: 4),
            Text(
              '${selectedIds.length} selected to bring',
              style: const TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted),
            ),
          ],
        );
      },
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({required this.document, required this.selected, required this.onToggle});

  final VaultDocument document;
  final bool selected;
  final void Function(String id, bool selected) onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onToggle(document.id, !selected),
      child: Row(
        children: [
          Checkbox(value: selected, onChanged: (value) => onToggle(document.id, value ?? false)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  '${document.category} · ${document.date}',
                  style: const TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Icon(Icons.folder_open_outlined, size: 28, color: CareSyncColors.inkFaint),
          SizedBox(height: 8),
          Text(
            'No records yet',
            style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 13, color: CareSyncColors.ink),
          ),
          SizedBox(height: 4),
          Text(
            'Prescriptions and reports you add in Medical Vault will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
