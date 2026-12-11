import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Copies a picked file into `<app documents>/vault/<fileName>`
/// and returns the permanent path, or null on failure.
///
/// The picker cache path must not be stored long-term (the OS may
/// purge it), so imported files are copied here instead.
Future<String?> copyToVault(String sourcePath, String fileName) async {
  try {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final vaultDirectory = Directory('${documentsDirectory.path}/vault');
    if (!await vaultDirectory.exists()) {
      await vaultDirectory.create(recursive: true);
    }
    final destination = File('${vaultDirectory.path}/$fileName');
    await File(sourcePath).copy(destination.path);
    return destination.path;
  } catch (e) {
    debugPrint('Failed to copy picked file into vault storage: $e');
    return null;
  }
}

/// Deletes a previously stored vault file, if it exists.
Future<void> deleteVaultFile(String? path) async {
  if (path == null || path.isEmpty) return;
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (e) {
    debugPrint('Failed to delete stored vault file: $e');
  }
}
