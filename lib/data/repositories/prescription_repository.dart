import 'package:sqflite_sqlcipher/sqflite.dart';
import '../database/database_helper.dart';
import '../models/prescription_model.dart';
import '../services/document_storage_service.dart';

class PrescriptionRepository {
  final DatabaseHelper _dbHelper;
  final DocumentStorageService _docStorage;

  PrescriptionRepository(this._dbHelper, this._docStorage);

  Future<List<PrescriptionModel>> getPrescriptions(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'prescriptions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return rows.map(PrescriptionModel.fromMap).toList();
  }

  Future<void> savePrescription(PrescriptionModel prescription) async {
    final db = await _dbHelper.database;
    await db.insert(
      'prescriptions',
      prescription.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deletePrescription(PrescriptionModel prescription) async {
    final db = await _dbHelper.database;
    await _docStorage.deleteEncryptedFile(prescription.encryptedFilePath);
    await db.delete('prescriptions', where: 'id = ?', whereArgs: [prescription.id]);
  }
}
