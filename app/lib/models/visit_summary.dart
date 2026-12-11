import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/database_service.dart';

/// Sentinel letting [VisitSummary.copyWith] distinguish "leave
/// unchanged" from "clear to null" for the nullable date field.
const Object _unset = Object();

/// Information a user prepares before a doctor appointment.
///
/// The model holds two logically independent groups of data:
/// - appointment: doctor, date/time, clinic, reason (all optional)
/// - preparation: symptoms, questions, medicines, notes and the
///   Medical Vault records selected to bring
///
/// Saving one group never touches the other (see [VisitSummaryStore]).
class VisitSummary {
  const VisitSummary({
    this.doctorName = '',
    this.appointmentDate,
    this.appointmentTime = '',
    this.clinic = '',
    this.reason = '',
    this.symptoms = '',
    this.questions = '',
    this.medicines = '',
    this.notes = '',
    this.selectedDocumentIds = const [],
  });

  // --- Appointment (optional) ---

  final String doctorName;

  /// Appointment day (no time-of-day), null when not set.
  final DateTime? appointmentDate;

  /// Appointment time as 'HH:mm' (24-hour, zero-padded),
  /// or '' when not set.
  final String appointmentTime;

  /// Clinic or hospital name (optional).
  final String clinic;

  /// Reason for the appointment (optional).
  final String reason;

  // --- Visit preparation ---

  /// Multiline free-text sections (one item per line).
  final String symptoms;
  final String questions;
  final String medicines;
  final String notes;

  /// IDs of Medical Vault documents selected in "Records to bring".
  final List<String> selectedDocumentIds;

  /// True when any appointment field has a value.
  bool get hasAppointment =>
      doctorName.trim().isNotEmpty ||
      appointmentDate != null ||
      appointmentTime.trim().isNotEmpty ||
      clinic.trim().isNotEmpty ||
      reason.trim().isNotEmpty;

  /// True when any preparation field has a value.
  bool get hasPreparation =>
      symptoms.trim().isNotEmpty ||
      questions.trim().isNotEmpty ||
      medicines.trim().isNotEmpty ||
      notes.trim().isNotEmpty ||
      selectedDocumentIds.isNotEmpty;

  bool get isEmpty => !hasAppointment && !hasPreparation;

  VisitSummary copyWith({
    String? doctorName,
    Object? appointmentDate = _unset,
    String? appointmentTime,
    String? clinic,
    String? reason,
    String? symptoms,
    String? questions,
    String? medicines,
    String? notes,
    List<String>? selectedDocumentIds,
  }) {
    return VisitSummary(
      doctorName: doctorName ?? this.doctorName,
      appointmentDate: identical(appointmentDate, _unset) ? this.appointmentDate : appointmentDate as DateTime?,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      clinic: clinic ?? this.clinic,
      reason: reason ?? this.reason,
      symptoms: symptoms ?? this.symptoms,
      questions: questions ?? this.questions,
      medicines: medicines ?? this.medicines,
      notes: notes ?? this.notes,
      selectedDocumentIds: selectedDocumentIds ?? this.selectedDocumentIds,
    );
  }
}

/// Store for the current visit summary.
/// Follows the same pattern as [DocumentStore]: a singleton
/// [ChangeNotifier] provided near the app root.
///
/// On supported platforms (Android etc.) the summary is loaded
/// from SQLite at startup and every save writes through to the
/// database first, so it survives app restarts. On web, sqflite
/// is unavailable and the store stays purely in-memory — behavior
/// there is unchanged.
///
/// Appointment and preparation data are saved independently:
/// [saveAppointment] never touches preparation fields (or the
/// selected document ids), and [savePreparation] never touches
/// appointment fields. Version 1 holds a single saved summary,
/// containing at most one upcoming appointment.
class VisitSummaryStore extends ChangeNotifier {
  VisitSummaryStore._() {
    _initialization = _loadFromDatabase();
  }

  static final VisitSummaryStore _instance = VisitSummaryStore._();

  static VisitSummaryStore get instance => _instance;

  VisitSummary _summary = const VisitSummary();

  late final Future<void> _initialization;

  /// Completes once the initial database load has finished
  /// (already complete on web, where loading is a no-op).
  Future<void> get initialization => _initialization;

  /// The most recently saved summary (empty until the first save).
  VisitSummary get summary => _summary;

  bool get hasSavedSummary => !_summary.isEmpty;

  /// Saves only the appointment fields; preparation data and
  /// selected document ids are left untouched.
  ///
  /// If every incoming appointment field is blank, any existing
  /// appointment is preserved (saving preparation must not erase
  /// it by accident). Use [removeAppointment] to delete an
  /// appointment intentionally.
  ///
  /// On supported platforms the database write happens first;
  /// returns false (summary unchanged) when it fails.
  Future<bool> saveAppointment({
    required String doctorName,
    required DateTime? appointmentDate,
    required String appointmentTime,
    required String clinic,
    required String reason,
  }) async {
    final incoming = VisitSummary(
      doctorName: doctorName,
      appointmentDate: appointmentDate,
      appointmentTime: appointmentTime,
      clinic: clinic,
      reason: reason,
    );
    if (!incoming.hasAppointment) return true;
    final candidate = _summary.copyWith(
      doctorName: doctorName,
      appointmentDate: appointmentDate,
      appointmentTime: appointmentTime,
      clinic: clinic,
      reason: reason,
    );
    if (!await _persist(candidate)) return false;
    _summary = candidate;
    notifyListeners();
    return true;
  }

  /// Saves only the preparation fields; appointment data is
  /// left untouched. Returns false (summary unchanged) when the
  /// database write fails.
  Future<bool> savePreparation({
    required String symptoms,
    required String questions,
    required String medicines,
    required String notes,
    required List<String> selectedDocumentIds,
  }) async {
    final candidate = _summary.copyWith(
      symptoms: symptoms,
      questions: questions,
      medicines: medicines,
      notes: notes,
      selectedDocumentIds: List<String>.unmodifiable(selectedDocumentIds),
    );
    if (!await _persist(candidate)) return false;
    _summary = candidate;
    notifyListeners();
    return true;
  }

  /// Intentionally removes the saved appointment only;
  /// preparation data and selected document ids are kept.
  /// Returns false (summary unchanged) when the database write
  /// fails.
  Future<bool> removeAppointment() async {
    final candidate = _summary.copyWith(
      doctorName: '',
      appointmentDate: null,
      appointmentTime: '',
      clinic: '',
      reason: '',
    );
    if (!await _persist(candidate)) return false;
    _summary = candidate;
    notifyListeners();
    return true;
  }

  /// Clears both appointment and preparation data, including
  /// the persisted row on supported platforms.
  Future<void> clear() async {
    if (DatabaseService.instance.isSupported) {
      try {
        await DatabaseService.instance.deleteVisitSummary();
      } catch (e) {
        debugPrint('Failed to clear visit summary from database: $e');
        return;
      }
    }
    _summary = const VisitSummary();
    notifyListeners();
  }

  /// Loads the saved summary from SQLite (supported platforms
  /// only). Runs once from the constructor.
  Future<void> _loadFromDatabase() async {
    if (!DatabaseService.instance.isSupported) return;
    try {
      final row = await DatabaseService.instance.getVisitSummary();
      if (row == null) return;
      // A save that raced ahead of this load wins over the stale read.
      if (!_summary.isEmpty) return;
      final loaded = _summaryFromRow(row);
      _summary = loaded.copyWith(
        selectedDocumentIds: List<String>.unmodifiable(loaded.selectedDocumentIds),
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load visit summary from database: $e');
    }
  }

  /// Writes the whole summary row. Returns true on web (no-op)
  /// and after a successful database write; false on failure.
  Future<bool> _persist(VisitSummary summary) async {
    if (!DatabaseService.instance.isSupported) return true;
    try {
      await DatabaseService.instance.updateVisitSummary(_summaryToRow(summary));
      return true;
    } catch (e) {
      debugPrint('Failed to save visit summary to database: $e');
      return false;
    }
  }

  static Map<String, Object?> _summaryToRow(VisitSummary summary) => {
    'doctor_name': summary.doctorName,
    'appointment_date': summary.appointmentDate?.toIso8601String(),
    'appointment_time': summary.appointmentTime,
    'clinic': summary.clinic,
    'reason': summary.reason,
    'symptoms': summary.symptoms,
    'questions': summary.questions,
    'medicines': summary.medicines,
    'notes': summary.notes,
    'selected_document_ids': jsonEncode(summary.selectedDocumentIds),
  };

  static VisitSummary _summaryFromRow(Map<String, Object?> row) => VisitSummary(
    doctorName: row['doctor_name'] as String? ?? '',
    appointmentDate: DateTime.tryParse(row['appointment_date'] as String? ?? ''),
    appointmentTime: row['appointment_time'] as String? ?? '',
    clinic: row['clinic'] as String? ?? '',
    reason: row['reason'] as String? ?? '',
    symptoms: row['symptoms'] as String? ?? '',
    questions: row['questions'] as String? ?? '',
    medicines: row['medicines'] as String? ?? '',
    notes: row['notes'] as String? ?? '',
    selectedDocumentIds: _decodeSelectedIds(row['selected_document_ids']),
  );

  static List<String> _decodeSelectedIds(Object? value) {
    if (value is! String || value.isEmpty) return const [];
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (e) {
      debugPrint('Failed to decode selected document ids: $e');
    }
    return const [];
  }
}
