import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../data/care_sync_store.dart';

/// Member 2: editable emergency health card backed by local storage.
class EmergencyCardScreen extends StatelessWidget {
  const EmergencyCardScreen({
    super.key,
    required this.store,
    this.navIndex = 0,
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
        final info = store.emergency;
        return Scaffold(
          appBar: CareSyncHeader(
            title: 'Emergency card',
            titleSize: 18,
            leading: CareSyncIconButton(
              icon: Icons.arrow_back_ios_new,
              tooltip: 'Back',
              onPressed: () => Navigator.maybePop(context),
            ),
            trailing: CareSyncIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'Edit card',
              onPressed: () => _edit(context),
            ),
          ),
          body: info.configured
              ? ListView(
                  padding: const EdgeInsets.all(CareSyncSpacing.page),
                  children: [
                    _IdCard(info: info),
                    const SizedBox(height: CareSyncSpacing.section),
                    Row(children: [
                      Expanded(child: _CriticalCard(title: 'ALLERGIES', values: info.allergies)),
                      const SizedBox(width: CareSyncSpacing.md),
                      Expanded(child: _ListCard(title: 'CONDITIONS', values: info.conditions)),
                    ]),
                    const SizedBox(height: CareSyncSpacing.section),
                    _ListCard(title: 'CURRENT MEDICATIONS', values: info.medications),
                    const SizedBox(height: CareSyncSpacing.section),
                    _ListCard(title: 'EMERGENCY CONTACTS', values: info.contacts),
                  ],
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(CareSyncSpacing.page),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.health_and_safety_outlined, size: 48, color: CareSyncColors.inkMuted),
                      const SizedBox(height: CareSyncSpacing.md),
                      const Text(
                        'No emergency card yet',
                        style: CareSyncTypography.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: CareSyncSpacing.sm),
                      const Text(
                        'Add your name, allergies, conditions and contacts for quick access.',
                        style: CareSyncTypography.body,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: CareSyncSpacing.section),
                      CareSyncButton(label: 'Set up emergency card', onPressed: () => _edit(context)),
                    ]),
                  ),
                ),
          bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
        );
      },
    );
  }

  Future<void> _edit(BuildContext context) async {
    final updated = await showDialog<EmergencyInfo>(
      context: context,
      builder: (_) => EmergencyFormDialog(info: store.emergency),
    );
    if (updated != null) store.updateEmergency(updated);
  }
}

class _IdCard extends StatelessWidget {
  const _IdCard({required this.info});

  final EmergencyInfo info;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(CareSyncSpacing.xl),
        decoration: BoxDecoration(
          gradient: CareSyncGradients.darkHeader,
          borderRadius: BorderRadius.circular(CareSyncRadius.hero),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('EMERGENCY HEALTH CARD', style: CareSyncTypography.eyebrow),
          const SizedBox(height: CareSyncSpacing.md),
          Text(info.name,
              style: CareSyncTypography.titleLarge.copyWith(color: CareSyncColors.surface)),
          if (info.dob.isNotEmpty) ...[
            const SizedBox(height: CareSyncSpacing.xs),
            Text('DOB ${info.dob}', style: _onDark),
          ],
          const SizedBox(height: CareSyncSpacing.md),
          Row(children: [
            _Stat(label: 'BLOOD', value: info.bloodType),
            const SizedBox(width: CareSyncSpacing.sm),
            _Stat(label: 'HEIGHT', value: info.height),
            const SizedBox(width: CareSyncSpacing.sm),
            _Stat(label: 'WEIGHT', value: info.weight),
          ]),
          if (info.insurance.isNotEmpty || info.policy.isNotEmpty) ...[
            const SizedBox(height: CareSyncSpacing.md),
            Text(
              [info.insurance, info.policy].where((s) => s.isNotEmpty).join(' · '),
              style: _onDark,
            ),
          ],
        ]),
      );

  static const TextStyle _onDark = TextStyle(
    fontFamily: 'InterTight',
    fontSize: 10.5,
    color: CareSyncColors.accentMuted,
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
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: CareSyncColors.inkDeep,
            borderRadius: BorderRadius.circular(CareSyncRadius.md),
          ),
          child: Column(children: [
            Text(label, style: CareSyncTypography.eyebrow),
            const SizedBox(height: 4),
            Text(
              value.isEmpty ? '—' : value,
              style: CareSyncTypography.titleSmall.copyWith(color: CareSyncColors.surface),
            ),
          ]),
        ),
      );
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.title, required this.values});

  final String title;
  final List<String> values;

  @override
  Widget build(BuildContext context) => CareSyncCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: CareSyncTypography.titleMedium),
          const SizedBox(height: CareSyncSpacing.sm),
          if (values.isEmpty)
            const Text('Not set', style: CareSyncTypography.body)
          else
            for (final value in values) ...[
              Text(value, style: CareSyncTypography.label),
              const SizedBox(height: CareSyncSpacing.xs),
            ],
        ]),
      );
}

/// Allergies are the safety-critical section: use the existing critical token
/// and dark action gradient so they are the loudest element on the card.
class _CriticalCard extends StatelessWidget {
  const _CriticalCard({required this.title, required this.values});

  final String title;
  final List<String> values;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(CareSyncSpacing.md),
        decoration: BoxDecoration(
          gradient: CareSyncGradients.darkAction,
          borderRadius: BorderRadius.circular(CareSyncRadius.card),
          boxShadow: CareSyncShadow.raised,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: CareSyncTypography.eyebrow),
          const SizedBox(height: CareSyncSpacing.sm),
          if (values.isEmpty)
            const Text('None recorded',
                style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.accentMuted))
          else
            for (final value in values) ...[
              Text(
                value,
                style: CareSyncTypography.label.copyWith(color: CareSyncColors.surface),
              ),
              const SizedBox(height: CareSyncSpacing.xs),
            ],
        ]),
      );
}

class EmergencyFormDialog extends StatefulWidget {
  const EmergencyFormDialog({super.key, required this.info});

  final EmergencyInfo info;

  @override
  State<EmergencyFormDialog> createState() => _EmergencyFormDialogState();
}

class _EmergencyFormDialogState extends State<EmergencyFormDialog> {
  late final TextEditingController _name;
  late final TextEditingController _dob;
  late final TextEditingController _blood;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _insurance;
  late final TextEditingController _policy;
  late final TextEditingController _allergies;
  late final TextEditingController _conditions;
  late final TextEditingController _medications;
  late final TextEditingController _contacts;

  @override
  void initState() {
    super.initState();
    final info = widget.info;
    _name = TextEditingController(text: info.name);
    _dob = TextEditingController(text: info.dob);
    _blood = TextEditingController(text: info.bloodType);
    _height = TextEditingController(text: info.height);
    _weight = TextEditingController(text: info.weight);
    _insurance = TextEditingController(text: info.insurance);
    _policy = TextEditingController(text: info.policy);
    _allergies = TextEditingController(text: info.allergies.join(', '));
    _conditions = TextEditingController(text: info.conditions.join(', '));
    _medications = TextEditingController(text: info.medications.join(', '));
    _contacts = TextEditingController(text: info.contacts.join(', '));
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _dob,
      _blood,
      _height,
      _weight,
      _insurance,
      _policy,
      _allergies,
      _conditions,
      _medications,
      _contacts,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Emergency card'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 360,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _field(_name, 'Full name'),
              _field(_dob, 'Date of birth (e.g. 14 Mar 1992)'),
              _field(_blood, 'Blood type'),
              _field(_height, 'Height'),
              _field(_weight, 'Weight'),
              _field(_insurance, 'Insurance provider'),
              _field(_policy, 'Policy number'),
              _field(_allergies, 'Allergies (comma-separated)'),
              _field(_conditions, 'Conditions (comma-separated)'),
              _field(_medications, 'Current medications (comma-separated)'),
              _field(_contacts, 'Contacts: Name · relation · phone (comma-separated)'),
            ]),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (_name.text.trim().isEmpty) return;
              Navigator.pop(
                context,
                widget.info.copyWith(
                  name: _name.text.trim(),
                  dob: _dob.text.trim(),
                  bloodType: _blood.text.trim(),
                  height: _height.text.trim(),
                  weight: _weight.text.trim(),
                  insurance: _insurance.text.trim(),
                  policy: _policy.text.trim(),
                  allergies: _allergies.text,
                  conditions: _conditions.text,
                  medications: _medications.text,
                  contacts: _contacts.text,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      );

  Widget _field(TextEditingController controller, String label) => Padding(
        padding: const EdgeInsets.only(bottom: CareSyncSpacing.sm),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
        ),
      );
}
