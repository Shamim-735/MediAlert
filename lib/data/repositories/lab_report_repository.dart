import 'package:sqflite_sqlcipher/sqflite.dart';
import '../database/database_helper.dart';
import '../models/lab_report_model.dart';
import '../services/document_storage_service.dart';

class LabReportRepository {
  final DatabaseHelper _dbHelper;
  final DocumentStorageService _docStorage;

  LabReportRepository(this._dbHelper, this._docStorage);

  Future<List<LabReportModel>> getLabReports(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'lab_reports',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'test_date DESC',
    );
    return rows.map(LabReportModel.fromMap).toList();
  }

  Future<void> saveLabReport(LabReportModel report) async {
    final db = await _dbHelper.database;
    await db.insert(
      'lab_reports',
      report.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteLabReport(LabReportModel report) async {
    final db = await _dbHelper.database;
    await _docStorage.deleteEncryptedFile(report.encryptedFilePath);
    await db.delete('lab_reports', where: 'id = ?', whereArgs: [report.id]);
  }
}
