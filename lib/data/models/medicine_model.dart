enum MedicationStatus { pending, taken, skipped, missed }

class MedicineModel {
  final String id;
  final String userId;
  final String name;
  final String category; // Antibiotic, NSAID, Antihistamine, ACE, Vitamin, etc.
  final String dosage; // e.g., "2 pills", "500mg"
  final String frequency; // e.g., "Daily", "Twice daily"
  final int durationDays;
  final String foodInstruction; // "Before eating", "After eating", "With food"
  final String description;
  final String iconType; // 'tablet', 'capsule', 'bottle', 'blister'
  final DateTime startDate;
  final bool isActive;

  const MedicineModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.dosage,
    required this.frequency,
    required this.durationDays,
    required this.foodInstruction,
    required this.description,
    required this.iconType,
    required this.startDate,
    this.isActive = true,
  });

  MedicineModel copyWith({
    String? name,
    String? category,
    String? dosage,
    String? frequency,
    int? durationDays,
    String? foodInstruction,
    String? description,
    String? iconType,
    DateTime? startDate,
    bool? isActive,
  }) {
    return MedicineModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      category: category ?? this.category,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      durationDays: durationDays ?? this.durationDays,
      foodInstruction: foodInstruction ?? this.foodInstruction,
      description: description ?? this.description,
      iconType: iconType ?? this.iconType,
      startDate: startDate ?? this.startDate,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'category': category,
        'dosage': dosage,
        'frequency': frequency,
        'duration_days': durationDays,
        'food_instruction': foodInstruction,
        'description': description,
        'icon_type': iconType,
        'start_date': startDate.toIso8601String(),
        'is_active': isActive ? 1 : 0,
      };

  factory MedicineModel.fromMap(Map<String, dynamic> map) => MedicineModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        name: map['name'] as String,
        category: map['category'] as String,
        dosage: map['dosage'] as String,
        frequency: map['frequency'] as String,
        durationDays: map['duration_days'] as int,
        foodInstruction: map['food_instruction'] as String,
        description: map['description'] as String? ?? '',
        iconType: map['icon_type'] as String? ?? 'tablet',
        startDate: DateTime.parse(map['start_date'] as String),
        isActive: (map['is_active'] as int? ?? 1) == 1,
      );
}

class MedicationScheduleModel {
  final String id;
  final String medicineId;
  final int hour;
  final int minute;
  final int notificationId;
  final bool isEnabled;

  const MedicationScheduleModel({
    required this.id,
    required this.medicineId,
    required this.hour,
    required this.minute,
    required this.notificationId,
    this.isEnabled = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'medicine_id': medicineId,
        'hour': hour,
        'minute': minute,
        'notification_id': notificationId,
        'is_enabled': isEnabled ? 1 : 0,
      };

  factory MedicationScheduleModel.fromMap(Map<String, dynamic> map) =>
      MedicationScheduleModel(
        id: map['id'] as String,
        medicineId: map['medicine_id'] as String,
        hour: map['hour'] as int,
        minute: map['minute'] as int,
        notificationId: map['notification_id'] as int,
        isEnabled: (map['is_enabled'] as int? ?? 1) == 1,
      );
}

class MedicationLogModel {
  final String id;
  final String medicineId;
  final String scheduleId;
  final String scheduledDate; // YYYY-MM-DD
  final MedicationStatus status;
  final DateTime? actionTime;
  final String? notes;

  const MedicationLogModel({
    required this.id,
    required this.medicineId,
    required this.scheduleId,
    required this.scheduledDate,
    required this.status,
    this.actionTime,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'medicine_id': medicineId,
        'schedule_id': scheduleId,
        'scheduled_date': scheduledDate,
        'status': status.name,
        'action_time': actionTime?.toIso8601String(),
        'notes': notes,
      };

  factory MedicationLogModel.fromMap(Map<String, dynamic> map) =>
      MedicationLogModel(
        id: map['id'] as String,
        medicineId: map['medicine_id'] as String,
        scheduleId: map['schedule_id'] as String,
        scheduledDate: map['scheduled_date'] as String,
        status: MedicationStatus.values.firstWhere(
          (e) => e.name == (map['status'] as String? ?? 'pending'),
          orElse: () => MedicationStatus.pending,
        ),
        actionTime: map['action_time'] != null
            ? DateTime.tryParse(map['action_time'] as String)
            : null,
        notes: map['notes'] as String?,
      );
}

/// Composite view model joining Medicine + Schedule + Today's Log for the Dashboard & Reminder screens.
class ScheduledDoseItem {
  final MedicineModel medicine;
  final MedicationScheduleModel schedule;
  final MedicationStatus status;
  final DateTime? takenAt;

  const ScheduledDoseItem({
    required this.medicine,
    required this.schedule,
    required this.status,
    this.takenAt,
  });
}
