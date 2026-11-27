import 'package:flutter/material.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/date_formatters.dart';
import '../database/database_helper.dart';
import '../models/medicine_model.dart';
import '../services/notification_service.dart';

class MedicineRepository {
  final DatabaseHelper _dbHelper;
  final NotificationService _notifications;
  static const _uuid = Uuid();

  MedicineRepository(this._dbHelper, this._notifications);

  Future<List<MedicineModel>> getMedicines(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'medicines',
      where: 'user_id = ? AND is_active = 1',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );
    return rows.map(MedicineModel.fromMap).toList();
  }

  Future<List<MedicationScheduleModel>> getSchedulesForMedicine(
      String medicineId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'medication_schedules',
      where: 'medicine_id = ?',
      whereArgs: [medicineId],
      orderBy: 'hour ASC, minute ASC',
    );
    return rows.map(MedicationScheduleModel.fromMap).toList();
  }

  Future<List<ScheduledDoseItem>> getScheduledDosesForDate(
    String userId,
    DateTime date,
  ) async {
    final db = await _dbHelper.database;
    final dateStr = DateFormatters.isoDate(date);
    final meds = await getMedicines(userId);
    final items = <ScheduledDoseItem>[];

    for (final med in meds) {
      final schedules = await getSchedulesForMedicine(med.id);
      for (final sch in schedules) {
        if (!sch.isEnabled) continue;
        final logRows = await db.query(
          'medication_logs',
          where: 'schedule_id = ? AND scheduled_date = ?',
          whereArgs: [sch.id, dateStr],
          limit: 1,
        );

        MedicationStatus status = MedicationStatus.pending;
        DateTime? takenAt;
        if (logRows.isNotEmpty) {
          final log = MedicationLogModel.fromMap(logRows.first);
          status = log.status;
          takenAt = log.actionTime;
        } else if (date.isBefore(
          DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
        )) {
          status = MedicationStatus.missed;
        }

        items.add(
          ScheduledDoseItem(
            medicine: med,
            schedule: sch,
            status: status,
            takenAt: takenAt,
          ),
        );
      }
    }

    items.sort((a, b) {
      final aMin = a.schedule.hour * 60 + a.schedule.minute;
      final bMin = b.schedule.hour * 60 + b.schedule.minute;
      return aMin.compareTo(bMin);
    });
    return items;
  }

  Future<Map<String, bool>> getWeekCompletionMap(
    String userId,
    List<DateTime> dates,
  ) async {
    final result = <String, bool>{};
    for (final d in dates) {
      final key = DateFormatters.isoDate(d);
      final doses = await getScheduledDosesForDate(userId, d);
      if (doses.isEmpty) {
        result[key] = false;
      } else {
        result[key] = doses.every((e) => e.status == MedicationStatus.taken);
      }
    }
    return result;
  }

  Future<List<MedicationLogModel>> getHistoryForMedicine(
      String medicineId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'medication_logs',
      where: 'medicine_id = ?',
      whereArgs: [medicineId],
      orderBy: 'scheduled_date DESC, action_time DESC',
    );
    return rows.map(MedicationLogModel.fromMap).toList();
  }

  Future<void> saveMedicineWithSchedules({
    required MedicineModel medicine,
    required List<TimeOfDay> reminderTimes,
  }) async {
    final db = await _dbHelper.database;

    // Cancel old notifications if updating
    final existingSchedules = await getSchedulesForMedicine(medicine.id);
    for (final old in existingSchedules) {
      await _notifications.cancel(old.notificationId);
    }

    await db.transaction((txn) async {
      await txn.insert(
        'medicines',
        medicine.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        'medication_schedules',
        where: 'medicine_id = ?',
        whereArgs: [medicine.id],
      );

      for (int i = 0; i < reminderTimes.length; i++) {
        final t = reminderTimes[i];
        final notifId = (medicine.id.hashCode.abs() % 40000) + i + 100;
        final sch = MedicationScheduleModel(
          id: _uuid.v4(),
          medicineId: medicine.id,
          hour: t.hour,
          minute: t.minute,
          notificationId: notifId,
        );
        await txn.insert('medication_schedules', sch.toMap());
        await _notifications.scheduleDailyMedicationReminder(
          id: notifId,
          medicineName: medicine.name,
          dosage: medicine.dosage,
          foodInstruction: medicine.foodInstruction,
          hour: t.hour,
          minute: t.minute,
          payload: '${medicine.id}|${sch.id}',
        );
      }
    });
  }

  Future<void> logDoseStatus({
    required String medicineId,
    required String scheduleId,
    required DateTime date,
    required MedicationStatus status,
    String? notes,
  }) async {
    final db = await _dbHelper.database;
    final dateStr = DateFormatters.isoDate(date);
    final existing = await db.query(
      'medication_logs',
      where: 'schedule_id = ? AND scheduled_date = ?',
      whereArgs: [scheduleId, dateStr],
      limit: 1,
    );

    final log = MedicationLogModel(
      id: existing.isNotEmpty ? existing.first['id'] as String : _uuid.v4(),
      medicineId: medicineId,
      scheduleId: scheduleId,
      scheduledDate: dateStr,
      status: status,
      actionTime: DateTime.now(),
      notes: notes,
    );

    await db.insert(
      'medication_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> snoozeDose(ScheduledDoseItem item, {Duration delay = const Duration(minutes: 15)}) async {
    await _notifications.scheduleSnoozeReminder(
      id: item.schedule.notificationId,
      medicineName: item.medicine.name,
      dosage: item.medicine.dosage,
      delay: delay,
      payload: '${item.medicine.id}|${item.schedule.id}',
    );
  }

  Future<void> deleteMedicine(String medicineId) async {
    final db = await _dbHelper.database;
    final schedules = await getSchedulesForMedicine(medicineId);
    for (final s in schedules) {
      await _notifications.cancel(s.notificationId);
    }
    await db.delete('medicines', where: 'id = ?', whereArgs: [medicineId]);
  }
}
