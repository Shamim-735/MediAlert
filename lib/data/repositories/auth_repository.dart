import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../database/seed_data.dart';
import '../models/user_model.dart';
import '../services/encryption_service.dart';

class AuthRepository {
  static const _activeUserKey = 'medialert_active_user_id';
  static const _onboardingKey = 'medialert_seen_onboarding';
  static const _localeKey = 'medialert_locale_code';

  final DatabaseHelper _dbHelper;
  final EncryptionService _encryption;
  final FlutterSecureStorage _storage;
  static const _uuid = Uuid();

  AuthRepository(
    this._dbHelper,
    this._encryption, {
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  Future<bool> hasSeenOnboarding() async =>
      (await _storage.read(key: _onboardingKey)) == 'true';

  Future<void> markOnboardingSeen() async =>
      _storage.write(key: _onboardingKey, value: 'true');

  Future<String> getSavedLocaleCode() async =>
      (await _storage.read(key: _localeKey)) ?? 'en';

  Future<void> saveLocaleCode(String code) async =>
      _storage.write(key: _localeKey, value: code);

  Future<UserModel?> getCurrentUser() async {
    final userId = await _storage.read(key: _activeUserKey);
    if (userId == null) return null;
    final db = await _dbHelper.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [userId]);
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final db = await _dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (existing.isNotEmpty) {
      throw Exception('An account with this email already exists.');
    }

    final user = UserModel(
      id: _uuid.v4(),
      fullName: fullName.trim(),
      email: normalizedEmail,
      passwordHash: _encryption.hashPassword(password, normalizedEmail),
      createdAt: DateTime.now(),
    );

    await db.insert('users', user.toMap());
    await SeedData.seedForUser(db, user.id);
    await _storage.write(key: _activeUserKey, value: user.id);
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final db = await _dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (rows.isEmpty) {
      throw Exception('No account found for this email.');
    }
    final user = UserModel.fromMap(rows.first);
    final hash = _encryption.hashPassword(password, normalizedEmail);
    if (user.passwordHash != hash) {
      throw Exception('Incorrect password. Please try again.');
    }
    await _storage.write(key: _activeUserKey, value: user.id);
    return user;
  }

  Future<UserModel> updateUser(UserModel user) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
    return user;
  }

  Future<void> logout() async {
    await _storage.delete(key: _activeUserKey);
  }
}
