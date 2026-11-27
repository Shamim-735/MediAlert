class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String passwordHash;
  final String? bloodGroup;
  final String? allergies;
  final String? emergencyContact;
  final bool biometricEnabled;
  final bool autoBackupEnabled;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    this.bloodGroup,
    this.allergies,
    this.emergencyContact,
    this.biometricEnabled = false,
    this.autoBackupEnabled = true,
    required this.createdAt,
  });

  UserModel copyWith({
    String? fullName,
    String? email,
    String? passwordHash,
    String? bloodGroup,
    String? allergies,
    String? emergencyContact,
    bool? biometricEnabled,
    bool? autoBackupEnabled,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'password_hash': passwordHash,
        'blood_group': bloodGroup,
        'allergies': allergies,
        'emergency_contact': emergencyContact,
        'biometric_enabled': biometricEnabled ? 1 : 0,
        'auto_backup_enabled': autoBackupEnabled ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        fullName: map['full_name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        bloodGroup: map['blood_group'] as String?,
        allergies: map['allergies'] as String?,
        emergencyContact: map['emergency_contact'] as String?,
        biometricEnabled: (map['biometric_enabled'] as int? ?? 0) == 1,
        autoBackupEnabled: (map['auto_backup_enabled'] as int? ?? 1) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
