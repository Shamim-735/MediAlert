import 'package:sqflite_sqlcipher/sqflite.dart';
import '../database/database_helper.dart';
import '../models/appointment_model.dart';
import '../services/notification_service.dart';

class AppointmentRepository {
  final DatabaseHelper _dbHelper;
  final NotificationService _notifications;

  AppointmentRepository(this._dbHelper, this._notifications);

  Future<List<AppointmentModel>> getAppointments(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'appointments',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date_time DESC',
    );
    return rows.map(AppointmentModel.fromMap).toList();
  }

  Future<void> saveAppointment(AppointmentModel appointment) async {
    final db = await _dbHelper.database;
    final notifId = appointment.notificationId ??
        (appointment.id.hashCode.abs() % 30000) + 60000;
    final toSave = appointment.copyWith(notificationId: notifId);

    await db.insert(
      'appointments',
      toSave.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (toSave.reminderEnabled && !toSave.isCompleted) {
      await _notifications.scheduleAppointmentReminder(
        id: notifId,
        doctorName: toSave.doctorName,
        clinic: toSave.clinic,
        appointmentTime: toSave.dateTime,
      );
    } else {
      await _notifications.cancel(notifId);
    }
  }

  Future<void> toggleCompleted(AppointmentModel appointment) async {
    final updated = appointment.copyWith(isCompleted: !appointment.isCompleted);
    await saveAppointment(updated);
  }

  Future<void> deleteAppointment(AppointmentModel appointment) async {
    final db = await _dbHelper.database;
    if (appointment.notificationId != null) {
      await _notifications.cancel(appointment.notificationId!);
    }
    await db.delete('appointments', where: 'id = ?', whereArgs: [appointment.id]);
  }
}
