class LabReportModel {
  final String id;
  final String userId;
  final String title;
  final String testCategory; // Blood Test, Biochemistry, Imaging, Hematology, etc.
  final String labName;
  final DateTime testDate;
  final String? summaryResult;
  final String? notes;
  final String? encryptedFilePath;
  final String? fileType; // 'pdf', 'jpg', 'png'

  const LabReportModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.testCategory,
    required this.labName,
    required this.testDate,
    this.summaryResult,
    this.notes,
    this.encryptedFilePath,
    this.fileType,
  });

  LabReportModel copyWith({
    String? title,
    String? testCategory,
    String? labName,
    DateTime? testDate,
    String? summaryResult,
    String? notes,
    String? encryptedFilePath,
    String? fileType,
  }) {
    return LabReportModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      testCategory: testCategory ?? this.testCategory,
      labName: labName ?? this.labName,
      testDate: testDate ?? this.testDate,
      summaryResult: summaryResult ?? this.summaryResult,
      notes: notes ?? this.notes,
      encryptedFilePath: encryptedFilePath ?? this.encryptedFilePath,
      fileType: fileType ?? this.fileType,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'test_category': testCategory,
        'lab_name': labName,
        'test_date': testDate.toIso8601String(),
        'summary_result': summaryResult,
        'notes': notes,
        'encrypted_file_path': encryptedFilePath,
        'file_type': fileType,
      };

  factory LabReportModel.fromMap(Map<String, dynamic> map) => LabReportModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        title: map['title'] as String,
        testCategory: map['test_category'] as String,
        labName: map['lab_name'] as String,
        testDate: DateTime.parse(map['test_date'] as String),
        summaryResult: map['summary_result'] as String?,
        notes: map['notes'] as String?,
        encryptedFilePath: map['encrypted_file_path'] as String?,
        fileType: map['file_type'] as String?,
      );
}
