import '../database/database_helper.dart';

enum SearchRecordType { prescription, medicine, labReport, appointment }

class UniversalSearchResult {
  final String id;
  final SearchRecordType type;
  final String title;
  final String subtitle;
  final String category;
  final DateTime date;

  const UniversalSearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.date,
  });
}

/// Searches across Prescriptions, Medicines, Lab Reports, Appointments, Doctors, Clinics, Dates, and Notes.
class SearchRepository {
  final DatabaseHelper _dbHelper;

  SearchRepository(this._dbHelper);

  Future<List<UniversalSearchResult>> searchAll({
    required String userId,
    required String query,
    SearchRecordType? filterType,
    bool newestFirst = true,
  }) async {
    final db = await _dbHelper.database;
    final q = '%${query.trim().toLowerCase()}%';
    final results = <UniversalSearchResult>[];

    if (filterType == null || filterType == SearchRecordType.medicine) {
      final meds = await db.query(
        'medicines',
        where:
            'user_id = ? AND (LOWER(name) LIKE ? OR LOWER(category) LIKE ? OR LOWER(dosage) LIKE ? OR LOWER(description) LIKE ?)',
        whereArgs: [userId, q, q, q, q],
      );
      for (final m in meds) {
        results.add(
          UniversalSearchResult(
            id: m['id'] as String,
            type: SearchRecordType.medicine,
            title: m['name'] as String,
            subtitle: '${m['dosage']} • ${m['food_instruction']}',
            category: m['category'] as String,
            date: DateTime.parse(m['start_date'] as String),
          ),
        );
      }
    }

    if (filterType == null || filterType == SearchRecordType.prescription) {
      final rxs = await db.query(
        'prescriptions',
        where:
            'user_id = ? AND (LOWER(title) LIKE ? OR LOWER(doctor_name) LIKE ? OR LOWER(hospital_clinic) LIKE ? OR LOWER(diagnosis) LIKE ? OR LOWER(COALESCE(notes, "")) LIKE ? OR date LIKE ?)',
        whereArgs: [userId, q, q, q, q, q, q],
      );
      for (final rx in rxs) {
        results.add(
          UniversalSearchResult(
            id: rx['id'] as String,
            type: SearchRecordType.prescription,
            title: rx['title'] as String,
            subtitle: '${rx['doctor_name']} • ${rx['hospital_clinic']}',
            category: rx['category'] as String,
            date: DateTime.parse(rx['date'] as String),
          ),
        );
      }
    }

    if (filterType == null || filterType == SearchRecordType.labReport) {
      final labs = await db.query(
        'lab_reports',
        where:
            'user_id = ? AND (LOWER(title) LIKE ? OR LOWER(test_category) LIKE ? OR LOWER(lab_name) LIKE ? OR LOWER(COALESCE(summary_result, "")) LIKE ? OR LOWER(COALESCE(notes, "")) LIKE ? OR test_date LIKE ?)',
        whereArgs: [userId, q, q, q, q, q, q],
      );
      for (final lab in labs) {
        results.add(
          UniversalSearchResult(
            id: lab['id'] as String,
            type: SearchRecordType.labReport,
            title: lab['title'] as String,
            subtitle: '${lab['lab_name']} • ${lab['summary_result'] ?? lab['test_category']}',
            category: lab['test_category'] as String,
            date: DateTime.parse(lab['test_date'] as String),
          ),
        );
      }
    }

    if (filterType == null || filterType == SearchRecordType.appointment) {
      final appts = await db.query(
        'appointments',
        where:
            'user_id = ? AND (LOWER(doctor_name) LIKE ? OR LOWER(specialization) LIKE ? OR LOWER(clinic) LIKE ? OR LOWER(COALESCE(notes, "")) LIKE ? OR date_time LIKE ?)',
        whereArgs: [userId, q, q, q, q, q],
      );
      for (final a in appts) {
        results.add(
          UniversalSearchResult(
            id: a['id'] as String,
            type: SearchRecordType.appointment,
            title: a['doctor_name'] as String,
            subtitle: '${a['specialization']} • ${a['clinic']}',
            category: a['specialization'] as String,
            date: DateTime.parse(a['date_time'] as String),
          ),
        );
      }
    }

    results.sort(
      (a, b) => newestFirst
          ? b.date.compareTo(a.date)
          : a.date.compareTo(b.date),
    );
    return results;
  }
}
