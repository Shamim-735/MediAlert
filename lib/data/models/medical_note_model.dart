class MedicalNoteModel {
  final String id;
  final String userId;
  final String entityType; // 'prescription', 'lab_report', 'appointment', 'general'
  final String? entityId;
  final String title;
  final String content;
  final DateTime updatedAt;

  const MedicalNoteModel({
    required this.id,
    required this.userId,
    required this.entityType,
    this.entityId,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': entityId,
        'title': title,
        'content': content,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory MedicalNoteModel.fromMap(Map<String, dynamic> map) =>
      MedicalNoteModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        entityType: map['entity_type'] as String,
        entityId: map['entity_id'] as String?,
        title: map['title'] as String,
        content: map['content'] as String,
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );
}
