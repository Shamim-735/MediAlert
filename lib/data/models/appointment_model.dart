class DoctorModel {
  final String id;
  final String name;
  final String specialization;
  final String clinic;
  final String? phone;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialization,
    required this.clinic,
    this.phone,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'specialization': specialization,
        'clinic': clinic,
        'phone': phone,
      };

  factory DoctorModel.fromMap(Map<String, dynamic> map) => DoctorModel(
        id: map['id'] as String,
        name: map['name'] as String,
        specialization: map['specialization'] as String,
        clinic: map['clinic'] as String,
        phone: map['phone'] as String?,
      );
}

class AppointmentModel {
  final String id;
  final String userId;
  final String? doctorId;
  final String doctorName;
  final String specialization;
  final String clinic;
  final DateTime dateTime;
  final String? notes;
  final bool reminderEnabled;
  final int? notificationId;
  final bool isCompleted;

  const AppointmentModel({
    required this.id,
    required this.userId,
    this.doctorId,
    required this.doctorName,
    required this.specialization,
    required this.clinic,
    required this.dateTime,
    this.notes,
    this.reminderEnabled = true,
    this.notificationId,
    this.isCompleted = false,
  });

  bool get isUpcoming => !isCompleted && dateTime.isAfter(DateTime.now().subtract(const Duration(hours: 1)));

  AppointmentModel copyWith({
    String? doctorName,
    String? specialization,
    String? clinic,
    DateTime? dateTime,
    String? notes,
    bool? reminderEnabled,
    int? notificationId,
    bool? isCompleted,
  }) {
    return AppointmentModel(
      id: id,
      userId: userId,
      doctorId: doctorId,
      doctorName: doctorName ?? this.doctorName,
      specialization: specialization ?? this.specialization,
      clinic: clinic ?? this.clinic,
      dateTime: dateTime ?? this.dateTime,
      notes: notes ?? this.notes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      notificationId: notificationId ?? this.notificationId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'doctor_id': doctorId,
        'doctor_name': doctorName,
        'specialization': specialization,
        'clinic': clinic,
        'date_time': dateTime.toIso8601String(),
        'notes': notes,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'notification_id': notificationId,
        'is_completed': isCompleted ? 1 : 0,
      };

  factory AppointmentModel.fromMap(Map<String, dynamic> map) =>
      AppointmentModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        doctorId: map['doctor_id'] as String?,
        doctorName: map['doctor_name'] as String,
        specialization: map['specialization'] as String,
        clinic: map['clinic'] as String,
        dateTime: DateTime.parse(map['date_time'] as String),
        notes: map['notes'] as String?,
        reminderEnabled: (map['reminder_enabled'] as int? ?? 1) == 1,
        notificationId: map['notification_id'] as int?,
        isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      );
}
