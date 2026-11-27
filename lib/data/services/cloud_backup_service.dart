import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../models/backup_metadata_model.dart';
import 'encryption_service.dart';

/// Encrypted Cloud Backup & Restore architecture.
/// Exports all user SQLite records into an AES-256 encrypted JSON vault bundle,
/// verifies SHA-256 integrity, optionally uploads over HTTPS when a cloud endpoint
/// is configured, and stores a local encrypted snapshot for offline resilience.
class CloudBackupService {
  final DatabaseHelper _dbHelper;
  final EncryptionService _encryption;
  final String? cloudEndpointUrl;
  static const _uuid = Uuid();

  CloudBackupService(
    this._dbHelper,
    this._encryption, {
    this.cloudEndpointUrl,
  });

  Future<Directory> _backupDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, 'medialert_backups'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<BackupMetadataModel> createEncryptedBackup({
    required String userId,
    required String mode,
  }) async {
    final db = await _dbHelper.database;

    final medicines = await db.query('medicines', where: 'user_id = ?', whereArgs: [userId]);
    final medIds = medicines.map((m) => m['id'] as String).toList();
    final schedules = medIds.isEmpty
        ? <Map<String, Object?>>[]
        : await db.query(
            'medication_schedules',
            where: 'medicine_id IN (${List.filled(medIds.length, '?').join(',')})',
            whereArgs: medIds,
          );
    final logs = medIds.isEmpty
        ? <Map<String, Object?>>[]
        : await db.query(
            'medication_logs',
            where: 'medicine_id IN (${List.filled(medIds.length, '?').join(',')})',
            whereArgs: medIds,
          );
    final prescriptions =
        await db.query('prescriptions', where: 'user_id = ?', whereArgs: [userId]);
    final labReports =
        await db.query('lab_reports', where: 'user_id = ?', whereArgs: [userId]);
    final appointments =
        await db.query('appointments', where: 'user_id = ?', whereArgs: [userId]);
    final notes =
        await db.query('medical_notes', where: 'user_id = ?', whereArgs: [userId]);

    final payload = {
      'schema_version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'user_id': userId,
      'medicines': medicines,
      'medication_schedules': schedules,
      'medication_logs': logs,
      'prescriptions': prescriptions,
      'lab_reports': labReports,
      'appointments': appointments,
      'medical_notes': notes,
    };

    final rawJson = jsonEncode(payload);
    final checksum = _encryption.sha256Checksum(rawJson);
    final encryptedBlob = await _encryption.encryptString(rawJson);

    final dir = await _backupDir();
    final backupId = _uuid.v4();
    final archivePath = p.join(dir.path, 'vault_$backupId.mfenc');
    await File(archivePath).writeAsString(encryptedBlob, flush: true);

    if (cloudEndpointUrl != null && cloudEndpointUrl!.isNotEmpty) {
      try {
        await http
            .post(
              Uri.parse(cloudEndpointUrl!),
              headers: {
                'Content-Type': 'application/json',
                'X-MediAlert-Checksum': checksum,
              },
              body: jsonEncode({
                'user_id': userId,
                'backup_id': backupId,
                'checksum': checksum,
                'ciphertext': encryptedBlob,
              }),
            )
            .timeout(const Duration(seconds: 15));
      } catch (_) {
        // Gracefully retain local encrypted snapshot when offline
      }
    }

    final totalRecords = medicines.length +
        prescriptions.length +
        labReports.length +
        appointments.length +
        notes.length;

    final metadata = BackupMetadataModel(
      id: backupId,
      userId: userId,
      timestamp: DateTime.now(),
      status: 'completed',
      mode: mode,
      recordCount: totalRecords,
      checksumSha256: checksum,
      encryptedArchivePath: archivePath,
    );

    await db.insert('backup_metadata', metadata.toMap());
    return metadata;
  }

  Future<int> restoreLatestBackup(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'backup_metadata',
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 'completed'],
      orderBy: 'timestamp DESC',
      limit: 1,
    );
    if (rows.isEmpty) {
      throw Exception('No encrypted backup found to restore.');
    }

    final meta = BackupMetadataModel.fromMap(rows.first);
    final file = File(meta.encryptedArchivePath);
    if (!await file.exists()) {
      throw Exception('Encrypted backup archive file is missing.');
    }

    final cipherText = await file.readAsString();
    final decryptedJson = await _encryption.decryptString(cipherText);
    final computedChecksum = _encryption.sha256Checksum(decryptedJson);
    if (computedChecksum != meta.checksumSha256) {
      throw Exception('Backup integrity check failed (SHA-256 mismatch).');
    }

    final data = jsonDecode(decryptedJson) as Map<String, dynamic>;
    var restoredCount = 0;

    await db.transaction((txn) async {
      for (final table in [
        'medicines',
        'medication_schedules',
        'medication_logs',
        'prescriptions',
        'lab_reports',
        'appointments',
        'medical_notes',
      ]) {
        final list = (data[table] as List<dynamic>? ?? []);
        for (final item in list) {
          await txn.insert(
            table,
            Map<String, dynamic>.from(item as Map),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          restoredCount++;
        }
      }
    });

    return restoredCount;
  }

  Future<List<BackupMetadataModel>> getBackupHistory(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'backup_metadata',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(BackupMetadataModel.fromMap).toList();
  }
}
