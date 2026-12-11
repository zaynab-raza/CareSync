/// Copies a picked file into permanent vault storage under
/// [fileName] and returns its permanent path, or null when
/// unsupported or on failure. Fallback implementation for
/// unsupported platforms.
Future<String?> copyToVault(String sourcePath, String fileName) async => null;

/// Deletes a previously stored vault file, if it exists.
/// No-op on unsupported platforms.
Future<void> deleteVaultFile(String? path) async {}
