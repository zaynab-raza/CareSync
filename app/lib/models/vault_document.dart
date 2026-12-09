import 'package:flutter/foundation.dart';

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

/// Simple in-memory document store shared across the app.
/// Uses ChangeNotifier for reactive updates.
class DocumentStore extends ChangeNotifier {
  DocumentStore._();

  static final DocumentStore _instance = DocumentStore._();

  static DocumentStore get instance => _instance;

  final List<VaultDocument> _documents = [];

  List<VaultDocument> get documents => List.unmodifiable(_documents);

  int get documentCount => _documents.length;

  int get prescriptionCount =>
      _documents.where((d) => d.category == 'Prescription').length;

  int get medicalReportCount =>
      _documents.where((d) => d.category == 'Medical Report').length;

  void addDocument(VaultDocument document) {
    _documents.insert(0, document);
    notifyListeners();
  }

  void removeDocument(String id) {
    _documents.removeWhere((d) => d.id == id);
    notifyListeners();
  }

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