import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/database_service.dart';
import '../services/vault_file_store.dart';

/// Represents a document in the Medical Vault.
class VaultDocument {
  VaultDocument({
    required this.id,
    required this.name,
    required this.category,
    required this.date,
    this.path,
    this.bytes,
    this.extension,
  }) : assert(
         (path != null && path.isNotEmpty) || (bytes != null && bytes.isNotEmpty),
         'Either path or bytes must be provided',
       );

  final String id;
  final String name;
  final String category; // 'Prescription' or 'Medical Report'
  final String date;
  final String? path; // Local file path (Android/iOS/desktop)
  final Uint8List? bytes; // File bytes (Flutter Web)
  final String? extension;

  String get fileExtension => extension ?? name.split('.').last.toLowerCase();

  bool get isImage => ['jpg', 'jpeg', 'png'].contains(fileExtension);
  bool get isPdf => fileExtension == 'pdf';

  /// Whether this document has accessible file data for the current platform.
  bool get hasFileData => kIsWeb ? (bytes != null && bytes!.isNotEmpty) : (path != null && path!.isNotEmpty);

  VaultDocument copyWith({
    String? id,
    String? name,
    String? category,
    String? date,
    String? path,
    Uint8List? bytes,
    String? extension,
  }) {
    return VaultDocument(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      date: date ?? this.date,
      path: path ?? this.path,
      bytes: bytes ?? this.bytes,
      extension: extension ?? this.extension,
    );
  }
}

/// Shared document store for the whole app.
/// Uses ChangeNotifier for reactive updates.
///
/// On supported platforms (Android etc.) metadata is loaded from
/// SQLite at startup and every add/remove is written through to
/// the database, so documents survive app restarts. On web,
/// sqflite is unavailable and the store stays purely in-memory
/// (bytes held in [VaultDocument.bytes]) — behavior there is
/// unchanged.
class DocumentStore extends ChangeNotifier {
  DocumentStore._() {
    // Load persisted documents (no-op on web).
    unawaited(_loadFromDatabase());
  }

  static final DocumentStore _instance = DocumentStore._();

  static DocumentStore get instance => _instance;

  final List<VaultDocument> _documents = [];

  List<VaultDocument> get documents => List.unmodifiable(_documents);

  int get documentCount => _documents.length;

  int get prescriptionCount =>
      _documents.where((d) => d.category == 'Prescription').length;

  int get medicalReportCount =>
      _documents.where((d) => d.category == 'Medical Report').length;

  /// Adds a document (newest first). On supported platforms the
  /// metadata row is written to SQLite first and the document is
  /// only shown once that write succeeds. Returns false when the
  /// database write fails. Duplicate ids are ignored.
  Future<bool> addDocument(VaultDocument document) async {
    if (_documents.any((d) => d.id == document.id)) return true;
    if (DatabaseService.instance.isSupported) {
      try {
        await DatabaseService.instance.insertDocument(_documentToRow(document));
      } catch (e) {
        debugPrint('Failed to save document to database: $e');
        return false;
      }
    }
    _documents.insert(0, document);
    notifyListeners();
    return true;
  }

  /// Removes a document: deletes its SQLite row first, then drops
  /// it from memory and deletes its stored file (if any). On web
  /// this is memory-only, as before. Returns false, changing
  /// nothing, when the document does not exist or the database
  /// deletion fails.
  Future<bool> removeDocument(String id) async {
    final index = _documents.indexWhere((d) => d.id == id);
    if (index == -1) return false;
    final document = _documents[index];
    if (DatabaseService.instance.isSupported) {
      try {
        await DatabaseService.instance.deleteDocument(id);
      } catch (e) {
        debugPrint('Failed to delete document from database: $e');
        return false;
      }
    }
    _documents.removeAt(index);
    notifyListeners();
    await deleteVaultFile(document.path);
    return true;
  }

  /// Renames a document: updates its SQLite row first (supported
  /// platforms), then swaps the in-memory copy. Only the display
  /// name changes — id, stored file path, extension, category,
  /// and date are untouched. Returns false, changing nothing,
  /// for an empty name, an unknown id, or a failed database write.
  Future<bool> renameDocument(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return false;
    final index = _documents.indexWhere((d) => d.id == id);
    if (index == -1) return false;
    final renamed = _documents[index].copyWith(name: trimmed);
    if (DatabaseService.instance.isSupported) {
      try {
        await DatabaseService.instance.updateDocument(_documentToRow(renamed));
      } catch (e) {
        debugPrint('Failed to rename document in database: $e');
        return false;
      }
    }
    _documents[index] = renamed;
    notifyListeners();
    return true;
  }

  /// Loads persisted document metadata into memory (supported
  /// platforms only). Runs once from the constructor; listeners
  /// are notified when loading completes.
  Future<void> _loadFromDatabase() async {
    if (!DatabaseService.instance.isSupported) return;
    try {
      final rows = List<Map<String, Object?>>.of(await DatabaseService.instance.getDocuments());
      // Ids are epoch-millis strings: newest first, like addDocument.
      rows.sort((a, b) {
        final aId = int.tryParse(a['id']?.toString() ?? '') ?? 0;
        final bId = int.tryParse(b['id']?.toString() ?? '') ?? 0;
        return bId.compareTo(aId);
      });
      for (final row in rows) {
        final document = _documentFromRow(row);
        if (!_documents.any((d) => d.id == document.id)) {
          _documents.add(document);
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load documents from database: $e');
    }
  }

  static Map<String, Object?> _documentToRow(VaultDocument document) => {
    'id': document.id,
    'name': document.name,
    'category': document.category,
    'date': document.date,
    'extension': document.extension,
    'file_path': document.path,
  };

  static VaultDocument _documentFromRow(Map<String, Object?> row) => VaultDocument(
    id: row['id'] as String? ?? '',
    name: row['name'] as String? ?? '',
    category: row['category'] as String? ?? '',
    date: row['date'] as String? ?? '',
    extension: row['extension'] as String?,
    path: row['file_path'] as String?,
  );

  void clear() {
    _documents.clear();
    notifyListeners();
  }

  List<VaultDocument> getFilteredDocuments({
    String category = 'All',
    String query = '',
  }) {
    var filtered = _documents;

    if (category != 'All') {
      // Normalize filter category (plural) to stored category (singular)
      final normalizedCategory = switch (category) {
        'Prescriptions' => 'Prescription',
        'Medical Reports' => 'Medical Report',
        _ => category,
      };
      filtered = filtered.where((d) => d.category == normalizedCategory).toList();
    }

    if (query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      filtered = filtered
          .where((d) => d.name.toLowerCase().contains(lowerQuery))
          .toList();
    }

    return filtered;
  }
}