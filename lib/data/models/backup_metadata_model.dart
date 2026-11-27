class BackupMetadataModel {
  final String id;
  final String userId;
  final DateTime timestamp;
  final String status; // 'completed', 'failed', 'restored'
  final String mode; // 'manual', 'automatic'
  final int recordCount;
  final String checksumSha256;
  final String encryptedArchivePath;

  const BackupMetadataModel({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.status,
    required this.mode,
    required this.recordCount,
    required this.checksumSha256,
    required this.encryptedArchivePath,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'timestamp': timestamp.toIso8601String(),
        'status': status,
        'mode': mode,
        'record_count': recordCount,
        'checksum_sha256': checksumSha256,
        'encrypted_archive_path': encryptedArchivePath,
      };

  factory BackupMetadataModel.fromMap(Map<String, dynamic> map) =>
      BackupMetadataModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        status: map['status'] as String,
        mode: map['mode'] as String,
        recordCount: map['record_count'] as int,
        checksumSha256: map['checksum_sha256'] as String,
        encryptedArchivePath: map['encrypted_archive_path'] as String,
      );
}
