export 'vault_file_store_stub.dart'
    if (dart.library.html) 'vault_file_store_web.dart'
    if (dart.library.io) 'vault_file_store_native.dart';
