import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DoseStatus { taken, skipped, snoozed, pending }

extension DoseStatusLabel on DoseStatus {
  String get label => switch (this) {
        DoseStatus.taken => 'Taken',
        DoseStatus.skipped => 'Skipped',
        DoseStatus.snoozed => 'Snoozed',
        DoseStatus.pending => 'Take now',
      };
}

class DoseEntry {
  const DoseEntry({
    required this.id,
    required this.time,
    required this.status,
  });

  final String id;
  final DateTime time;
  final DoseStatus status;

  DoseEntry copyWith({DoseStatus? status, DateTime? time}) => DoseEntry(
        id: id,
        time: time ?? this.time,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time.toIso8601String(),
        'status': status.name,
      };

  factory DoseEntry.fromJson(Map<String, dynamic> json) => DoseEntry(
        id: json['id'] as String,
        time: DateTime.parse(json['time'] as String),
        status: DoseStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => DoseStatus.pending,
        ),
      );
}

class Medicine {
  Medicine({
    required this.id,
    required this.name,
    required this.strength,
    required this.form,
    required this.dosage,
    required this.instructions,
    required this.scheduleMinutes,
    this.expiry,
    this.remaining = 0,
    this.prescriber = '',
    this.active = true,
    this.remindersEnabled = true,
    List<DoseEntry>? doses,
  }) : doses = doses ?? <DoseEntry>[];

  final String id;
  final String name;
  final String strength;
  final String form;
  final String dosage;
  final String instructions;
  final List<int> scheduleMinutes;
  final DateTime? expiry;
  final int remaining;
  final String prescriber;
  final bool active;
  final bool remindersEnabled;
  final List<DoseEntry> doses;

  Medicine copyWith({
    String? name,
    String? strength,
    String? form,
    String? dosage,
    String? instructions,
    List<int>? scheduleMinutes,
    DateTime? expiry,
    bool clearExpiry = false,
    int? remaining,
    String? prescriber,
    bool? active,
    bool? remindersEnabled,
    List<DoseEntry>? doses,
  }) =>
      Medicine(
        id: id,
        name: name ?? this.name,
        strength: strength ?? this.strength,
        form: form ?? this.form,
        dosage: dosage ?? this.dosage,
        instructions: instructions ?? this.instructions,
        scheduleMinutes: scheduleMinutes ?? this.scheduleMinutes,
        expiry: clearExpiry ? null : (expiry ?? this.expiry),
        remaining: remaining ?? this.remaining,
        prescriber: prescriber ?? this.prescriber,
        active: active ?? this.active,
        remindersEnabled: remindersEnabled ?? this.remindersEnabled,
        doses: doses ?? this.doses,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'strength': strength,
        'form': form,
        'dosage': dosage,
        'instructions': instructions,
        'scheduleMinutes': scheduleMinutes,
        'expiry': expiry?.toIso8601String(),
        'remaining': remaining,
        'prescriber': prescriber,
        'active': active,
        'remindersEnabled': remindersEnabled,
        'doses': doses.map((d) => d.toJson()).toList(),
      };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
        id: json['id'] as String,
        name: json['name'] as String,
        strength: (json['strength'] as String?) ?? '',
        form: (json['form'] as String?) ?? '',
        dosage: (json['dosage'] as String?) ?? '',
        instructions: (json['instructions'] as String?) ?? '',
        scheduleMinutes: (json['scheduleMinutes'] as List<dynamic>?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            <int>[],
        expiry: json['expiry'] == null ? null : DateTime.parse(json['expiry'] as String),
        remaining: (json['remaining'] as num?)?.toInt() ?? 0,
        prescriber: (json['prescriber'] as String?) ?? '',
        active: (json['active'] as bool?) ?? true,
        remindersEnabled: (json['remindersEnabled'] as bool?) ?? true,
        doses: ((json['doses'] as List<dynamic>?) ?? const [])
            .map((d) => DoseEntry.fromJson(d as Map<String, dynamic>))
            .toList(),
      );
}

class CustomReminder {
  const CustomReminder({
    required this.id,
    required this.title,
    required this.note,
    required this.due,
    this.done = false,
  });

  final String id;
  final String title;
  final String note;
  final DateTime due;
  final bool done;

  CustomReminder copyWith({bool? done}) =>
      CustomReminder(id: id, title: title, note: note, due: due, done: done ?? this.done);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'due': due.toIso8601String(),
        'done': done,
      };

  factory CustomReminder.fromJson(Map<String, dynamic> json) => CustomReminder(
        id: json['id'] as String,
        title: json['title'] as String,
        note: (json['note'] as String?) ?? '',
        due: DateTime.parse(json['due'] as String),
        done: (json['done'] as bool?) ?? false,
      );
}

class HealthEntry {
  const HealthEntry({
    required this.id,
    required this.type,
    required this.value,
    required this.note,
    required this.at,
  });

  final String id;
  final String type;
  final String value;
  final String note;
  final DateTime at;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'value': value,
        'note': note,
        'at': at.toIso8601String(),
      };

  factory HealthEntry.fromJson(Map<String, dynamic> json) => HealthEntry(
        id: json['id'] as String,
        type: json['type'] as String,
        value: json['value'] as String,
        note: (json['note'] as String?) ?? '',
        at: DateTime.parse(json['at'] as String),
      );
}

class EmergencyInfo {
  const EmergencyInfo({
    this.name = '',
    this.dob = '',
    this.bloodType = '',
    this.height = '',
    this.weight = '',
    this.insurance = '',
    this.policy = '',
    this.allergies = const <String>[],
    this.conditions = const <String>[],
    this.medications = const <String>[],
    this.contacts = const <String>[],
  });

  final String name;
  final String dob;
  final String bloodType;
  final String height;
  final String weight;
  final String insurance;
  final String policy;
  final List<String> allergies;
  final List<String> conditions;
  final List<String> medications;
  final List<String> contacts;

  bool get configured => name.trim().isNotEmpty;

  static List<String> _split(String value) => value
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  EmergencyInfo copyWith({
    String? name,
    String? dob,
    String? bloodType,
    String? height,
    String? weight,
    String? insurance,
    String? policy,
    String? allergies,
    String? conditions,
    String? medications,
    String? contacts,
  }) =>
      EmergencyInfo(
        name: name ?? this.name,
        dob: dob ?? this.dob,
        bloodType: bloodType ?? this.bloodType,
        height: height ?? this.height,
        weight: weight ?? this.weight,
        insurance: insurance ?? this.insurance,
        policy: policy ?? this.policy,
        allergies: allergies == null ? this.allergies : _split(allergies),
        conditions: conditions == null ? this.conditions : _split(conditions),
        medications: medications == null ? this.medications : _split(medications),
        contacts: contacts == null ? this.contacts : _split(contacts),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'dob': dob,
        'bloodType': bloodType,
        'height': height,
        'weight': weight,
        'insurance': insurance,
        'policy': policy,
        'allergies': allergies,
        'conditions': conditions,
        'medications': medications,
        'contacts': contacts,
      };

  factory EmergencyInfo.fromJson(Map<String, dynamic> json) => EmergencyInfo(
        name: (json['name'] as String?) ?? '',
        dob: (json['dob'] as String?) ?? '',
        bloodType: (json['bloodType'] as String?) ?? '',
        height: (json['height'] as String?) ?? '',
        weight: (json['weight'] as String?) ?? '',
        insurance: (json['insurance'] as String?) ?? '',
        policy: (json['policy'] as String?) ?? '',
        allergies: ((json['allergies'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        conditions: ((json['conditions'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        medications: ((json['medications'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        contacts: ((json['contacts'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

String formatDoseTime(int minutes) {
  final hour = minutes ~/ 60;
  final minute = minutes % 60;
  final suffix = hour >= 12 ? 'PM' : 'AM';
  final h12 = hour % 12 == 0 ? 12 : hour % 12;
  return '${h12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $suffix';
}

List<int> parseSchedule(String text) {
  final result = <int>[];
  for (final part in text.split(RegExp(r'[,\n]'))) {
    final cleaned = part.trim();
    if (cleaned.isEmpty) continue;
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$', caseSensitive: false).firstMatch(cleaned);
    if (match == null) continue;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final mer = match.group(3)?.toUpperCase();
    if (mer == 'PM' && hour < 12) hour += 12;
    if (mer == 'AM' && hour == 12) hour = 0;
    if (hour < 24 && minute < 60) result.add(hour * 60 + minute);
  }
  result.sort();
  return result;
}

/// Member 2 state: medicines, doses, reminders, emergency card, health log.
/// Persisted locally with SharedPreferences so it works on web and mobile.
class CareSyncStore extends ChangeNotifier {
  CareSyncStore(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'caresync_member2_v1';

  List<Medicine> medicines = <Medicine>[];
  List<CustomReminder> reminders = <CustomReminder>[];
  List<HealthEntry> healthEntries = <HealthEntry>[];
  EmergencyInfo emergency = const EmergencyInfo();

  Future<void> load() async {
    final raw = _prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        _apply(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Keep empty state if stored data is corrupt.
      }
    }
    _ensureTodayDoses();
    _commit();
  }

  void _apply(Map<String, dynamic> json) {
    medicines = ((json['medicines'] as List<dynamic>?) ?? const [])
        .map((m) => Medicine.fromJson(m as Map<String, dynamic>))
        .toList();
    reminders = ((json['reminders'] as List<dynamic>?) ?? const [])
        .map((r) => CustomReminder.fromJson(r as Map<String, dynamic>))
        .toList();
    healthEntries = ((json['healthEntries'] as List<dynamic>?) ?? const [])
        .map((h) => HealthEntry.fromJson(h as Map<String, dynamic>))
        .toList();
    emergency = json['emergency'] == null
        ? const EmergencyInfo()
        : EmergencyInfo.fromJson(json['emergency'] as Map<String, dynamic>);
  }

  void _persist() {
    final data = <String, dynamic>{
      'medicines': medicines.map((m) => m.toJson()).toList(),
      'reminders': reminders.map((r) => r.toJson()).toList(),
      'healthEntries': healthEntries.map((h) => h.toJson()).toList(),
      'emergency': emergency.toJson(),
    };
    unawaited(_prefs.setString(_key, jsonEncode(data)));
  }

  void _commit() {
    _persist();
    notifyListeners();
  }

  void _ensureTodayDoses() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final medicine in medicines) {
      final existing = medicine.doses
          .where((d) => d.time.isAfter(today) && d.time.isBefore(today.add(const Duration(days: 1))))
          .map((d) => d.time.hour * 60 + d.time.minute)
          .toSet();
      for (final minute in medicine.scheduleMinutes) {
        if (existing.contains(minute)) continue;
        medicine.doses.add(DoseEntry(
          id: '${medicine.id}-${today.toIso8601String()}-$minute',
          time: DateTime(today.year, today.month, today.day, minute ~/ 60, minute % 60),
          status: DoseStatus.pending,
        ));
      }
    }
  }

  List<DoseEntry> get todaysDoses {
    _ensureTodayDoses();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final doses = <DoseEntry>[];
    for (final medicine in medicines) {
      for (final dose in medicine.doses) {
        if (dose.time.isAfter(today) &&
            dose.time.isBefore(today.add(const Duration(days: 1)))) {
          doses.add(dose);
        }
      }
    }
    doses.sort((a, b) => a.time.compareTo(b.time));
    return doses;
  }

  Medicine? medicineFor(DoseEntry dose) {
    for (final medicine in medicines) {
      if (medicine.doses.any((d) => d.id == dose.id)) return medicine;
    }
    return null;
  }

  List<Medicine> get expiringMedicines {
    final now = DateTime.now();
    return medicines.where((m) {
      if (m.expiry == null) return false;
      return m.expiry!.difference(now).inDays <= 14;
    }).toList()
      ..sort((a, b) => a.expiry!.compareTo(b.expiry!));
  }

  double get adherence7Days {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    var total = 0;
    var taken = 0;
    for (final medicine in medicines) {
      for (final dose in medicine.doses) {
        if (dose.time.isBefore(cutoff)) continue;
        total++;
        if (dose.status == DoseStatus.taken) taken++;
      }
    }
    return total == 0 ? 0 : taken / total;
  }

  void addMedicine(Medicine medicine) {
    medicines.add(medicine);
    _ensureTodayDoses();
    _commit();
  }

  void updateMedicine(Medicine medicine) {
    final index = medicines.indexWhere((m) => m.id == medicine.id);
    if (index == -1) return;
    medicines[index] = medicine;
    _ensureTodayDoses();
    _commit();
  }

  void deleteMedicine(String id) {
    medicines.removeWhere((m) => m.id == id);
    _commit();
  }

  void setDoseStatus(String medicineId, String doseId, DoseStatus status) {
    Medicine? medicine;
    for (final m in medicines) {
      if (m.id == medicineId) {
        medicine = m;
        break;
      }
    }
    if (medicine == null) return;
    final index = medicine.doses.indexWhere((d) => d.id == doseId);
    if (index == -1) return;
    var dose = medicine.doses[index];
    if (status == DoseStatus.snoozed) {
      dose = dose.copyWith(
        status: DoseStatus.snoozed,
        time: dose.time.add(const Duration(minutes: 15)),
      );
    } else {
      dose = dose.copyWith(status: status);
    }
    medicine.doses[index] = dose;
    _commit();
  }

  void addReminder(CustomReminder reminder) {
    reminders.add(reminder);
    _commit();
  }

  void toggleReminder(String id) {
    final index = reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;
    reminders[index] = reminders[index].copyWith(done: !reminders[index].done);
    _commit();
  }

  void deleteReminder(String id) {
    reminders.removeWhere((r) => r.id == id);
    _commit();
  }

  void updateEmergency(EmergencyInfo info) {
    emergency = info;
    _commit();
  }

  void addHealthEntry(HealthEntry entry) {
    healthEntries.insert(0, entry);
    _commit();
  }

  void deleteHealthEntry(String id) {
    healthEntries.removeWhere((h) => h.id == id);
    _commit();
  }
}
