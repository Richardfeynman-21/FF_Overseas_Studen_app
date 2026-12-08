import 'dart:convert';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

/// Provider for accessing the singleton [SecureStorageService].
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Production-grade Secure Storage Service leveraging hardware-backed Keystore/Keychain.
///
/// Encrypts and persists sensitive authentication tokens, student profile summaries,
/// and unique device fingerprints.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  // ---------------------------------------------------------------------------
  // Authentication Tokens
  // ---------------------------------------------------------------------------

  /// Persists new Access & Refresh tokens, optionally recording expiration timestamp
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    DateTime? expiresAt,
  }) async {
    try {
      await _storage.write(
          key: AppConstants.keyAccessToken, value: accessToken);
      await _storage.write(
          key: AppConstants.keyRefreshToken, value: refreshToken);
      if (expiresAt != null) {
        await _storage.write(
          key: AppConstants.keyTokenExpiry,
          value: expiresAt.toIso8601String(),
        );
      }
    } catch (e) {
      throw CacheException(
        message: 'Failed to securely persist authentication tokens: $e',
      );
    }
  }

  /// Updates only the Access Token (e.g. after silent refresh)
  Future<void> saveAccessToken(String accessToken) async {
    try {
      await _storage.write(
          key: AppConstants.keyAccessToken, value: accessToken);
    } catch (e) {
      throw CacheException(
          message: 'Failed to securely update access token: $e');
    }
  }

  /// Retrieves the persisted Access Token or null if not present
  Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: AppConstants.keyAccessToken);
    } catch (e) {
      throw CacheException(
          message: 'Failed to read access token from secure storage: $e');
    }
  }

  /// Retrieves the persisted Refresh Token or null if not present
  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: AppConstants.keyRefreshToken);
    } catch (e) {
      throw CacheException(
          message: 'Failed to read refresh token from secure storage: $e');
    }
  }

  /// Retrieves token expiry time if recorded
  Future<DateTime?> getTokenExpiry() async {
    try {
      final expiryStr = await _storage.read(key: AppConstants.keyTokenExpiry);
      if (expiryStr != null && expiryStr.isNotEmpty) {
        return DateTime.tryParse(expiryStr);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Wipes all stored authentication tokens from secure storage
  Future<void> clearTokens() async {
    try {
      await _storage.delete(key: AppConstants.keyAccessToken);
      await _storage.delete(key: AppConstants.keyRefreshToken);
      await _storage.delete(key: AppConstants.keyTokenExpiry);
    } catch (e) {
      throw CacheException(
          message: 'Failed to clear authentication tokens: $e');
    }
  }

  /// Checks if an active non-empty access token is stored
  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.trim().isNotEmpty;
  }

  // ---------------------------------------------------------------------------
  // Device Fingerprint
  // ---------------------------------------------------------------------------

  /// Retrieves existing device fingerprint or creates a cryptographically random
  /// 32-character identifier and persists it.
  Future<String> getOrCreateDeviceFingerprint() async {
    try {
      var fingerprint =
          await _storage.read(key: AppConstants.keyDeviceFingerprint);
      if (fingerprint == null || fingerprint.isEmpty) {
        fingerprint = _generateDeviceFingerprint();
        await _storage.write(
          key: AppConstants.keyDeviceFingerprint,
          value: fingerprint,
        );
      }
      return fingerprint;
    } catch (e) {
      // Fallback in-memory generated fingerprint if storage fails
      return _generateDeviceFingerprint();
    }
  }

  String _generateDeviceFingerprint() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  // ---------------------------------------------------------------------------
  // Cached Student Profile Summary
  // ---------------------------------------------------------------------------

  /// Persists student profile data as encrypted JSON string
  Future<void> saveStudentData(Map<String, dynamic> studentData) async {
    try {
      final jsonStr = jsonEncode(studentData);
      await _storage.write(key: AppConstants.keyStudentData, value: jsonStr);
    } catch (e) {
      throw CacheException(
          message: 'Failed to securely persist student profile: $e');
    }
  }

  /// Retrieves and decodes the persisted student profile data
  Future<Map<String, dynamic>?> getStudentData() async {
    try {
      final jsonStr = await _storage.read(key: AppConstants.keyStudentData);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        return jsonDecode(jsonStr) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Clears student profile data
  Future<void> clearStudentData() async {
    try {
      await _storage.delete(key: AppConstants.keyStudentData);
    } catch (e) {
      throw CacheException(message: 'Failed to clear student profile: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Full Session Wipe
  // ---------------------------------------------------------------------------

  /// Clears all secure user credentials, student profile, and session caches
  Future<void> wipeSession() async {
    await clearTokens();
    await clearStudentData();
  }
}
