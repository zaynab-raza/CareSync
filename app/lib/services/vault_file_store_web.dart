/// Web has no app documents directory: picked files live in
/// memory as bytes (see DocumentStore), so there is nothing to
/// copy or delete on disk.
Future<String?> copyToVault(String sourcePath, String fileName) async => null;

/// No stored files exist on web; nothing to delete.
Future<void> deleteVaultFile(String? path) async {}
