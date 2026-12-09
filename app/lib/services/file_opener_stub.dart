import '../../models/vault_document.dart';

/// Opens a document on the current platform.
/// Returns true if successful, false otherwise.
/// This is a fallback implementation for unsupported platforms.
Future<bool> openDocument(VaultDocument document) async => false;