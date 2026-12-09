import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';

import '../../models/vault_document.dart';

/// Opens a document on native platforms (Android, iOS, desktop) using open_filex.
Future<bool> openDocument(VaultDocument document) async {
  if (kIsWeb) return false;

  final path = document.path;
  if (path == null || path.isEmpty) {
    return false;
  }

  try {
    final file = File(path);
    if (!await file.exists()) {
      return false;
    }

    final result = await OpenFilex.open(path);
    return result.type == ResultType.done;
  } catch (e) {
    return false;
  }
}