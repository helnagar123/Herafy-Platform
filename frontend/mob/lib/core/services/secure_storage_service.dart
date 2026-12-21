import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:flutter_application_1/core/services/logger_service.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';

/// Encrypted [StorageService] backed by `flutter_secure_storage` for sensitive
/// session values such as authentication tokens.
class SecureStorageService implements StorageService {
  /// Creates a [SecureStorageService] with an optional injectable storage instance.
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readString(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      LoggerService.warning(
        'Secure storage read failed for key "$key"; treating entry as absent.',
        tag: 'STORAGE',
      );
      return null;
    }
  }

  @override
  Future<void> writeString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  @override
  Future<void> remove(String key) async {
    try {
      await _storage.delete(key: key);
    } on PlatformException {
      LoggerService.warning(
        'Secure storage delete failed for key "$key".',
        tag: 'STORAGE',
      );
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.deleteAll();
    } on PlatformException {
      LoggerService.warning('Secure storage clear failed.', tag: 'STORAGE');
    }
  }
}
