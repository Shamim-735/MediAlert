import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/date_formatters.dart';
import '../models/appointment_model.dart';
import '../models/lab_report_model.dart';
import '../models/medicine_model.dart';
import '../models/prescription_model.dart';

/// Seeds realistic initial Bangladesh medical records for a new user on mobile SQLite.
class SeedData {
  SeedData._();

  static const _uuid = Uuid();

  static Future<void> seedForUser(Database db, String userId) async {
    final existing = await db.query(
      'medicines',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final todayStr = DateFormatters.isoDate(now);
    final yesterdayStr =
        DateFormatters.isoDate(now.subtract(const Duration(days: 1)));

    final medicines = [
      MedicineModel(
        id: 'med_napa_$userId',
        userId: userId,
        name: 'Napa',
        category: 'NSAID',
        dosage: '1 tablet (500mg)',
        frequency: 'Daily',
        durationDays: 14,
        foodInstruction: 'After eating',
        description:
            'Paracetamol 500mg (Beximco) for fever and mild-to-moderate pain relief.',
        iconType: 'tablet',
        startDate: now.subtract(const Duration(days: 5)),
      ),
      MedicineModel(
        id: 'med_seclo_$userId',
        userId: userId,
        name: 'Seclo',
        category: 'Gastric',
        dosage: '1 capsule (20mg)',
        frequency: 'Daily',
        durationDays: 30,
        foodInstruction: 'Before eating',
        description:
            'Omeprazole 20mg (Square) proton pump inhibitor for acidity and GERD.',
        iconType: 'capsule',
        startDate: now.subtract(const Duration(days: 4)),
      ),
      MedicineModel(
        id: 'med_fexo_$userId',
        userId: userId,
        name: 'Fexo',
        category: 'Antihistamine',
        dosage: '1 tablet (120mg)',
        frequency: 'Daily',
        durationDays: 14,
        foodInstruction: 'After eating',
        description:
            'Non-drowsy Fexofenadine 120mg (Square) for seasonal allergies.',
        iconType: 'blister',
        startDate: now.subtract(const Duration(days: 4)),
      ),
      MedicineModel(
        id: 'med_moxacil_$userId',
        userId: userId,
        name: 'Moxacil',
        category: 'Antibiotic',
        dosage: '1 capsule (500mg)',
        frequency: 'Twice daily',
        durationDays: 7,
        foodInstruction: 'After eating',
        description:
            'Amoxicillin 500mg (Square) broad-spectrum penicillin antibiotic.',
        iconType: 'bottle',
        startDate: now.subtract(const Duration(days: 2)),
      ),
      MedicineModel(
        id: 'med_osartil_$userId',
        userId: userId,
        name: 'Osartil',
        category: 'ACE',
        dosage: '50mg',
        frequency: 'Daily',
        durationDays: 90,
        foodInstruction: 'After eating',
        description:
            'Losartan Potassium 50mg (Incepta) for healthy blood pressure control.',
        iconType: 'tablet',
        startDate: now.subtract(const Duration(days: 10)),
      ),
    ];

    final schedules = [
      MedicationScheduleModel(
        id: 'sch_seclo_$userId',
        medicineId: 'med_seclo_$userId',
        hour: 8,
        minute: 0,
        notificationId: 1001,
      ),
      MedicationScheduleModel(
        id: 'sch_fexo_$userId',
        medicineId: 'med_fexo_$userId',
        hour: 10,
        minute: 0,
        notificationId: 1002,
      ),
      MedicationScheduleModel(
        id: 'sch_moxacil_$userId',
        medicineId: 'med_moxacil_$userId',
        hour: 13,
        minute: 30,
        notificationId: 1003,
      ),
      MedicationScheduleModel(
        id: 'sch_osartil_$userId',
        medicineId: 'med_osartil_$userId',
        hour: 20,
        minute: 0,
        notificationId: 1004,
      ),
    ];

    final batch = db.batch();

    for (final med in medicines) {
      batch.insert('medicines', med.toMap());
    }
    for (final sch in schedules) {
      batch.insert('medication_schedules', sch.toMap());
      batch.insert(
        'medication_logs',
        MedicationLogModel(
          id: _uuid.v4(),
          medicineId: sch.medicineId,
          scheduleId: sch.id,
          scheduledDate: yesterdayStr,
          status: MedicationStatus.taken,
          actionTime: now.subtract(const Duration(days: 1)),
        ).toMap(),
      );
    }

    batch.insert(
      'medication_logs',
      MedicationLogModel(
        id: _uuid.v4(),
        medicineId: 'med_seclo_$userId',
        scheduleId: 'sch_seclo_$userId',
        scheduledDate: todayStr,
        status: MedicationStatus.pending,
      ).toMap(),
    );

    final dr1 = DoctorModel(
      id: _uuid.v4(),
      name: 'Dr. Mahmudul Hasan',
      specialization: 'Internal Medicine',
      clinic: 'Square Hospitals Ltd., Dhaka',
      phone: '+880 1711-000111',
    );
    final dr2 = DoctorModel(
      id: _uuid.v4(),
      name: 'Dr. Farhana Rahman',
      specialization: 'Cardiology',
      clinic: 'Evercare Hospital Chattogram',
      phone: '+880 1819-000222',
    );
    batch.insert('doctors', dr1.toMap());
    batch.insert('doctors', dr2.toMap());

    batch.insert(
      'prescriptions',
      PrescriptionModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Seasonal Allergy & Gastric Plan',
        doctorName: dr1.name,
        hospitalClinic: dr1.clinic,
        diagnosis: 'Allergic Rhinitis & Acidity',
        category: 'Antihistamine',
        date: now.subtract(const Duration(days: 4)),
        notes: 'Take Seclo 20mg before breakfast and Fexo 120mg after dinner.',
      ).toMap(),
    );
    batch.insert(
      'prescriptions',
      PrescriptionModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Cardiovascular Maintenance Rx',
        doctorName: dr2.name,
        hospitalClinic: dr2.clinic,
        diagnosis: 'Mild Hypertension',
        category: 'Cardiology',
        date: now.subtract(const Duration(days: 12)),
        notes: 'Continue Osartil 50mg nightly; check blood pressure twice weekly.',
      ).toMap(),
    );

    batch.insert(
      'lab_reports',
      LabReportModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Complete Blood Count (CBC)',
        testCategory: 'Blood Test',
        labName: 'Popular Diagnostic Centre',
        testDate: now.subtract(const Duration(days: 6)),
        summaryResult: 'All markers within normal reference range',
        notes: 'Hemoglobin 13.8 g/dL, WBC 6.4 K/uL, Platelets 245 K/uL.',
      ).toMap(),
    );
    batch.insert(
      'lab_reports',
      LabReportModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Lipid Panel & Metabolic Screen',
        testCategory: 'Biochemistry',
        labName: 'Chevron Clinical Laboratory',
        testDate: now.subtract(const Duration(days: 20)),
        summaryResult: 'LDL 98 mg/dL • HDL 62 mg/dL • Fasting Glucose 91 mg/dL',
        notes: 'Follow-up recheck recommended in 6 months.',
      ).toMap(),
    );

    batch.insert(
      'appointments',
      AppointmentModel(
        id: _uuid.v4(),
        userId: userId,
        doctorId: dr2.id,
        doctorName: dr2.name,
        specialization: dr2.specialization,
        clinic: dr2.clinic,
        dateTime: now.add(const Duration(days: 3, hours: 2)),
        notes: 'Bring recent blood pressure log and CBC report.',
        reminderEnabled: true,
        notificationId: 2001,
      ).toMap(),
    );
    batch.insert(
      'appointments',
      AppointmentModel(
        id: _uuid.v4(),
        userId: userId,
        doctorId: dr1.id,
        doctorName: dr1.name,
        specialization: dr1.specialization,
        clinic: dr1.clinic,
        dateTime: now.subtract(const Duration(days: 14)),
        notes: 'Annual wellness exam completed; renewed prescriptions.',
        reminderEnabled: false,
        isCompleted: true,
      ).toMap(),
    );

    await batch.commit(noResult: true);
  }
}
