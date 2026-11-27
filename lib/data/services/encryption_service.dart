import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Handles AES-256 encryption for local medical documents, cloud backup payloads,
/// SQLCipher database key storage, and salted password hashing.
class EncryptionService {
  static const _dbKeyStorageKey = 'medialert_sqlcipher_key_v1';
  static const _aesKeyStorageKey = 'medialert_aes256_key_v1';

  final FlutterSecureStorage _secureStorage;

  EncryptionService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  /// Returns or generates a 32-byte hex key for SQLCipher database encryption.
  Future<String> getOrCreateDatabasePassword() async {
    final existing = await _secureStorage.read(key: _dbKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = _generateRandomBase64(32);
    await _secureStorage.write(key: _dbKeyStorageKey, value: generated);
    return generated;
  }

  /// Returns or generates a 256-bit AES key stored securely in Keychain / Keystore.
  Future<enc.Key> _getOrCreateAesKey() async {
    final existing = await _secureStorage.read(key: _aesKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      return enc.Key.fromBase64(existing);
    }
    final key = enc.Key.fromSecureRandom(32);
    await _secureStorage.write(key: _aesKeyStorageKey, value: key.base64);
    return key;
  }

  /// Encrypts raw file bytes with AES-256-CBC and prepends the random 16-byte IV.
  Future<Uint8List> encryptBytes(Uint8List plainBytes) async {
    final key = await _getOrCreateAesKey();
    final iv = enc.IV.fromSecureRandom(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encryptBytes(plainBytes, iv: iv);
    final output = BytesBuilder()
      ..add(iv.bytes)
      ..add(encrypted.bytes);
    return output.toBytes();
  }

  /// Decrypts bytes encrypted by [encryptBytes] (reads first 16 bytes as IV).
  Future<Uint8List> decryptBytes(Uint8List cipherWithIv) async {
    if (cipherWithIv.length <= 16) {
      throw const FormatException('Corrupted encrypted document payload.');
    }
    final key = await _getOrCreateAesKey();
    final iv = enc.IV(cipherWithIv.sublist(0, 16));
    final cipherBytes = cipherWithIv.sublist(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final decrypted = encrypter.decryptBytes(enc.Encrypted(cipherBytes), iv: iv);
    return Uint8List.fromList(decrypted);
  }

  /// Encrypts a UTF-8 JSON string for cloud backup transport & storage.
  Future<String> encryptString(String plainText) async {
    final bytes = Uint8List.fromList(utf8.encode(plainText));
    final encrypted = await encryptBytes(bytes);
    return base64Encode(encrypted);
  }

  /// Decrypts a Base64 string produced by [encryptString].
  Future<String> decryptString(String base64Payload) async {
    final raw = base64Decode(base64Payload);
    final decrypted = await decryptBytes(raw);
    return utf8.decode(decrypted);
  }

  String hashPassword(String password, String email) {
    final normalized = '${email.trim().toLowerCase()}::$password::medialert_v1';
    return sha256.convert(utf8.encode(normalized)).toString();
  }

  String sha256Checksum(String content) {
    return sha256.convert(utf8.encode(content)).toString();
  }

  String _generateRandomBase64(int length) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
