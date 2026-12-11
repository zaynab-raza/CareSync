import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite foundation for CareSync persistence (Android-first).
///
/// Owns the `caresync.db` file in the app documents directory and
/// the two v1 tables:
/// - `documents` — Medical Vault document metadata (file bytes
///   live on disk; `file_path` points at the stored copy).
/// - `visit_summary` — the single saved Doctor Visit Summary +
///   upcoming appointment (exactly one row, `id = 1`).
///
/// Rows are exchanged as plain maps (column name → value); models
/// will map to/from these maps when the stores are integrated.
/// All queries are parameterized.
///
/// sqflite does not run on Flutter Web, so every entry point is
/// guarded by [isSupported]: on Chrome the existing in-memory
/// behavior is unchanged (callers must check before use).
class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static const String _databaseName = 'caresync.db';
  static const int _databaseVersion = 1;
  static const String _documentsTable = 'documents';
  static const String _visitSummaryTable = 'visit_summary';

  /// The visit summary table holds exactly one row.
  static const int _visitSummaryId = 1;

  Future<Database>? _databaseFuture;

  /// True on platforms where sqflite is available. False on web,
  /// where callers must keep using the in-memory stores.
  bool get isSupported => !kIsWeb;

  /// The opened database, initialized on first use. Concurrent
  /// callers share the same opening future, so initialization
  /// happens exactly once.
  Future<Database> get database {
    if (!isSupported) {
      return Future.error(
        UnsupportedError('DatabaseService is not supported on web yet'),
      );
    }
    return _databaseFuture ??= _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/$_databaseName';
    return openDatabase(path, version: _databaseVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE $_documentsTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        extension TEXT,
        file_path TEXT
      )
    ''');
    batch.execute('''
      CREATE TABLE $_visitSummaryTable (
        id INTEGER PRIMARY KEY CHECK (id = $_visitSummaryId),
        doctor_name TEXT NOT NULL DEFAULT '',
        appointment_date TEXT,
        appointment_time TEXT NOT NULL DEFAULT '',
        clinic TEXT NOT NULL DEFAULT '',
        reason TEXT NOT NULL DEFAULT '',
        symptoms TEXT NOT NULL DEFAULT '',
        questions TEXT NOT NULL DEFAULT '',
        medicines TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        selected_document_ids TEXT NOT NULL DEFAULT '[]'
      )
    ''');
    await batch.commit(noResult: true);
  }

  // --- Documents -------------------------------------------------

  /// Inserts a document row, replacing any row with the same id.
  /// Expected keys: id, name, category, date, extension, file_path.
  Future<void> insertDocument(Map<String, Object?> document) async {
    final db = await database;
    await db.insert(_documentsTable, document, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// All document rows, in no particular order.
  Future<List<Map<String, Object?>>> getDocuments() async {
    final db = await database;
    return db.query(_documentsTable);
  }

  /// One document row by id, or null when absent.
  Future<Map<String, Object?>?> getDocumentById(String id) async {
    final db = await database;
    final rows = await db.query(_documentsTable, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  /// Updates the row matching `document['id']`.
  Future<void> updateDocument(Map<String, Object?> document) async {
    final db = await database;
    await db.update(_documentsTable, document, where: 'id = ?', whereArgs: [document['id']]);
  }

  /// Deletes the document row with the given id.
  Future<void> deleteDocument(String id) async {
    final db = await database;
    await db.delete(_documentsTable, where: 'id = ?', whereArgs: [id]);
  }

  // --- Visit summary (single row) --------------------------------

  /// Saves the visit summary row, replacing any existing one.
  /// Expected keys: doctor_name, appointment_date (ISO-8601 text
  /// or null), appointment_time ('HH:mm' or ''), clinic, reason,
  /// symptoms, questions, medicines, notes, selected_document_ids
  /// (JSON-encoded list text).
  Future<void> insertVisitSummary(Map<String, Object?> summary) async {
    final db = await database;
    await db.insert(
      _visitSummaryTable,
      {...summary, 'id': _visitSummaryId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// The saved visit summary row, or null when none was saved yet.
  Future<Map<String, Object?>?> getVisitSummary() async {
    final db = await database;
    final rows = await db.query(
      _visitSummaryTable,
      where: 'id = ?',
      whereArgs: [_visitSummaryId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  /// Updates the visit summary row, inserting it first if absent.
  Future<void> updateVisitSummary(Map<String, Object?> summary) async {
    final db = await database;
    final updated = await db.update(
      _visitSummaryTable,
      summary,
      where: 'id = ?',
      whereArgs: [_visitSummaryId],
    );
    if (updated == 0) {
      await insertVisitSummary(summary);
    }
  }

  /// Deletes the visit summary row (appointment + preparation).
  Future<void> deleteVisitSummary() async {
    final db = await database;
    await db.delete(_visitSummaryTable, where: 'id = ?', whereArgs: [_visitSummaryId]);
  }
}
