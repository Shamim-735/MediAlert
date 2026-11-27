import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import '../services/encryption_service.dart';

/// Normalized, SQLCipher-encrypted SQLite database with all 10 tables & query indexes.
class DatabaseHelper {
  static const _dbName = 'medialert_encrypted.db';
  static const _dbVersion = 1;

  final EncryptionService _encryptionService;
  Database? _database;

  DatabaseHelper(this._encryptionService);

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(docsDir.path, _dbName);
    final password = await _encryptionService.getOrCreateDatabasePassword();

    return openDatabase(
      dbPath,
      password: password,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Users
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        blood_group TEXT,
        allergies TEXT,
        emergency_contact TEXT,
        biometric_enabled INTEGER NOT NULL DEFAULT 0,
        auto_backup_enabled INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Doctors
    await db.execute('''
      CREATE TABLE doctors (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        specialization TEXT NOT NULL,
        clinic TEXT NOT NULL,
        phone TEXT
      )
    ''');

    // 3. Medicines
    await db.execute('''
      CREATE TABLE medicines (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        dosage TEXT NOT NULL,
        frequency TEXT NOT NULL,
        duration_days INTEGER NOT NULL,
        food_instruction TEXT NOT NULL,
        description TEXT,
        icon_type TEXT NOT NULL DEFAULT 'tablet',
        start_date TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // 4. MedicationSchedules
    await db.execute('''
      CREATE TABLE medication_schedules (
        id TEXT PRIMARY KEY,
        medicine_id TEXT NOT NULL,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        notification_id INTEGER NOT NULL,
        is_enabled INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE
      )
    ''');

    // 5. MedicationLogs
    await db.execute('''
      CREATE TABLE medication_logs (
        id TEXT PRIMARY KEY,
        medicine_id TEXT NOT NULL,
        schedule_id TEXT NOT NULL,
        scheduled_date TEXT NOT NULL,
        status TEXT NOT NULL,
        action_time TEXT,
        notes TEXT,
        FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE,
        FOREIGN KEY (schedule_id) REFERENCES medication_schedules(id) ON DELETE CASCADE
      )
    ''');

    // 6. Prescriptions
    await db.execute('''
      CREATE TABLE prescriptions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        doctor_name TEXT NOT NULL,
        hospital_clinic TEXT NOT NULL,
        diagnosis TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        encrypted_file_path TEXT,
        file_type TEXT,
        notes TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // 7. LabReports
    await db.execute('''
      CREATE TABLE lab_reports (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        test_category TEXT NOT NULL,
        lab_name TEXT NOT NULL,
        test_date TEXT NOT NULL,
        summary_result TEXT,
        notes TEXT,
        encrypted_file_path TEXT,
        file_type TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // 8. Appointments
    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        doctor_id TEXT,
        doctor_name TEXT NOT NULL,
        specialization TEXT NOT NULL,
        clinic TEXT NOT NULL,
        date_time TEXT NOT NULL,
        notes TEXT,
        reminder_enabled INTEGER NOT NULL DEFAULT 1,
        notification_id INTEGER,
        is_completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE SET NULL
      )
    ''');

    // 9. MedicalNotes
    await db.execute('''
      CREATE TABLE medical_notes (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        entity_type TEXT NOT NULL,
        entity_id TEXT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // 10. BackupMetadata
    await db.execute('''
      CREATE TABLE backup_metadata (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        status TEXT NOT NULL,
        mode TEXT NOT NULL,
        record_count INTEGER NOT NULL,
        checksum_sha256 TEXT NOT NULL,
        encrypted_archive_path TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Performance Indexes for fast dashboard, calendar, and universal search
    await db.execute('CREATE INDEX idx_medicines_user ON medicines(user_id, category)');
    await db.execute('CREATE INDEX idx_schedules_med ON medication_schedules(medicine_id)');
    await db.execute('CREATE INDEX idx_logs_date ON medication_logs(scheduled_date, schedule_id)');
    await db.execute('CREATE INDEX idx_prescriptions_date ON prescriptions(user_id, date DESC)');
    await db.execute('CREATE INDEX idx_lab_reports_date ON lab_reports(user_id, test_date DESC)');
    await db.execute('CREATE INDEX idx_appointments_date ON appointments(user_id, date_time DESC)');
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
