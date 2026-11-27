class PrescriptionModel {
  final String id;
  final String userId;
  final String title;
  final String doctorName;
  final String hospitalClinic;
  final String diagnosis;
  final String category;
  final DateTime date;
  final String? encryptedFilePath;
  final String? fileType; // 'pdf', 'jpg', 'png'
  final String? notes;

  const PrescriptionModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.doctorName,
    required this.hospitalClinic,
    required this.diagnosis,
    required this.category,
    required this.date,
    this.encryptedFilePath,
    this.fileType,
    this.notes,
  });

  PrescriptionModel copyWith({
    String? title,
    String? doctorName,
    String? hospitalClinic,
    String? diagnosis,
    String? category,
    DateTime? date,
    String? encryptedFilePath,
    String? fileType,
    String? notes,
  }) {
    return PrescriptionModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      doctorName: doctorName ?? this.doctorName,
      hospitalClinic: hospitalClinic ?? this.hospitalClinic,
      diagnosis: diagnosis ?? this.diagnosis,
      category: category ?? this.category,
      date: date ?? this.date,
      encryptedFilePath: encryptedFilePath ?? this.encryptedFilePath,
      fileType: fileType ?? this.fileType,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'doctor_name': doctorName,
        'hospital_clinic': hospitalClinic,
        'diagnosis': diagnosis,
        'category': category,
        'date': date.toIso8601String(),
        'encrypted_file_path': encryptedFilePath,
        'file_type': fileType,
        'notes': notes,
      };

  factory PrescriptionModel.fromMap(Map<String, dynamic> map) =>
      PrescriptionModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        title: map['title'] as String,
        doctorName: map['doctor_name'] as String,
        hospitalClinic: map['hospital_clinic'] as String,
        diagnosis: map['diagnosis'] as String,
        category: map['category'] as String,
        date: DateTime.parse(map['date'] as String),
        encryptedFilePath: map['encrypted_file_path'] as String?,
        fileType: map['file_type'] as String?,
        notes: map['notes'] as String?,
      );
}
