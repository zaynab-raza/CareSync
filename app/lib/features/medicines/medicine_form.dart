import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../data/care_sync_store.dart';

/// Add / edit form for a Member 2 medicine record.
class MedicineFormDialog extends StatefulWidget {
  const MedicineFormDialog({super.key, this.medicine});

  final Medicine? medicine;

  static Future<Medicine?> show(BuildContext context, {Medicine? medicine}) {
    return showDialog<Medicine>(
      context: context,
      builder: (_) => MedicineFormDialog(medicine: medicine),
    );
  }

  @override
  State<MedicineFormDialog> createState() => _MedicineFormDialogState();
}

class _MedicineFormDialogState extends State<MedicineFormDialog> {
  late final TextEditingController _name;
  late final TextEditingController _strength;
  late final TextEditingController _form;
  late final TextEditingController _dosage;
  late final TextEditingController _instructions;
  late final TextEditingController _schedule;
  late final TextEditingController _remaining;
  late final TextEditingController _prescriber;
  DateTime? _expiry;
  bool _active = true;
  bool _reminders = true;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final m = widget.medicine;
    _name = TextEditingController(text: m?.name ?? '');
    _strength = TextEditingController(text: m?.strength ?? '');
    _form = TextEditingController(text: m?.form ?? '');
    _dosage = TextEditingController(text: m?.dosage ?? '');
    _instructions = TextEditingController(text: m?.instructions ?? '');
    _schedule = TextEditingController(
      text: m == null
          ? ''
          : m.scheduleMinutes.map(formatDoseTime).join(', '),
    );
    _remaining = TextEditingController(text: m?.remaining.toString() ?? '');
    _prescriber = TextEditingController(text: m?.prescriber ?? '');
    _expiry = m?.expiry;
    _active = m?.active ?? true;
    _reminders = m?.remindersEnabled ?? true;
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _strength,
      _form,
      _dosage,
      _instructions,
      _schedule,
      _remaining,
      _prescriber,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? now.add(const Duration(days: 30)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _expiry = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final original = widget.medicine;
    final saved = Medicine(
      id: original?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      strength: _strength.text.trim(),
      form: _form.text.trim(),
      dosage: _dosage.text.trim(),
      instructions: _instructions.text.trim(),
      scheduleMinutes: parseSchedule(_schedule.text),
      expiry: _expiry,
      remaining: int.tryParse(_remaining.text.trim()) ?? 0,
      prescriber: _prescriber.text.trim(),
      active: _active,
      remindersEnabled: _reminders,
      doses: original?.doses ?? const <DoseEntry>[],
    );
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.medicine == null ? 'Add medicine' : 'Edit medicine'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 360,
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _field(_name, 'Medicine name', required: true),
              _field(_strength, 'Strength (e.g. 1000 IU)'),
              _field(_form, 'Form (capsule, tablet, ...)'),
              _field(_dosage, 'Dosage (e.g. 1 capsule)'),
              _field(_instructions, 'Instructions (e.g. After breakfast)'),
              _field(
                _schedule,
                'Times (e.g. 8:00 AM, 9:00 PM)',
                helper: 'Comma-separated times. Leave blank for as-needed medicines.',
              ),
              const SizedBox(height: CareSyncSpacing.sm),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickExpiry,
                    icon: const Icon(Icons.event, size: 16),
                    label: Text(_expiry == null
                        ? 'Expiry date'
                        : 'Expires ${_expiry!.day}/${_expiry!.month}/${_expiry!.year}'),
                  ),
                ),
                if (_expiry != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 16),
                    tooltip: 'Clear expiry',
                    onPressed: () => setState(() => _expiry = null),
                  ),
              ]),
              _field(_remaining, 'Amount remaining', keyboard: TextInputType.number),
              _field(_prescriber, 'Prescriber'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active', style: TextStyle(fontSize: 13)),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reminders', style: TextStyle(fontSize: 13)),
                value: _reminders,
                onChanged: (v) => setState(() => _reminders = v),
              ),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        CareSyncButton(label: 'Save', onPressed: _save),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    String? helper,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: CareSyncSpacing.sm),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          helperMaxLines: 2,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        validator: required
            ? (value) => (value == null || value.trim().isEmpty) ? 'Required' : null
            : null,
      ),
    );
  }
}
