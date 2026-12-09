// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

import 'package:flutter/foundation.dart';

import '../../models/vault_document.dart';

/// Opens a document on Flutter Web using blob URLs.
Future<bool> openDocument(VaultDocument document) async {
  if (!kIsWeb) return false;

  final bytes = document.bytes;
  if (bytes == null || bytes.isEmpty) {
    return false;
  }

  try {
    final mimeType = _getMimeType(document.fileExtension);
    final blob = html.Blob([bytes], mimeType);
    final url = html.Url.createObjectUrlFromBlob(blob);

    // Open in new tab
    html.window.open(url, '_blank');

    // Revoke the object URL after a delay to allow the browser to load it
    Future.delayed(const Duration(seconds: 10), () {
      html.Url.revokeObjectUrl(url);
    });

    return true;
  } catch (e) {
    return false;
  }
}

String _getMimeType(String extension) {
  switch (extension.toLowerCase()) {
    case 'pdf':
      return 'application/pdf';
    case 'jpg':
    case 'jpeg':
      return 'image/jpeg';
    case 'png':
      return 'image/png';
    default:
      return 'application/octet-stream';
  }
}