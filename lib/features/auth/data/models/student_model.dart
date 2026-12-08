/// Student data model matching the Rust backend schema.
///
/// Contains all student profile fields returned by the core Rust/Axum service.
class Student {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? country;
  final String? preferredDestination;
  final String? preferredDegreeLevel;
  final String? preferredIntake;
  final Map<String, dynamic>? profileData;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool emailVerified;
  final String? status;
  final String? assignedAgentId;

  const Student({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.country,
    this.preferredDestination,
    this.preferredDegreeLevel,
    this.preferredIntake,
    this.profileData,
    this.createdAt,
    this.updatedAt,
    this.emailVerified = false,
    this.status,
    this.assignedAgentId,
  });

  /// Full display name derived from first and last name fields.
  String get fullName {
    final parts = <String>[
      if (firstName != null && firstName!.isNotEmpty) firstName!,
      if (lastName != null && lastName!.isNotEmpty) lastName!,
    ];
    return parts.isNotEmpty ? parts.join(' ') : email;
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String?,
      country: json['country'] as String?,
      preferredDestination: json['preferred_destination'] as String?,
      preferredDegreeLevel: json['preferred_degree_level'] as String?,
      preferredIntake: json['preferred_intake'] as String?,
      profileData: json['profile_data'] is Map<String, dynamic>
          ? json['profile_data'] as Map<String, dynamic>
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      emailVerified: json['email_verified'] as bool? ?? false,
      status: json['status'] as String?,
      assignedAgentId: json['assigned_agent_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'country': country,
      'preferred_destination': preferredDestination,
      'preferred_degree_level': preferredDegreeLevel,
      'preferred_intake': preferredIntake,
      'profile_data': profileData,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'email_verified': emailVerified,
      'status': status,
      'assigned_agent_id': assignedAgentId,
    };
  }

  Student copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? country,
    String? preferredDestination,
    String? preferredDegreeLevel,
    String? preferredIntake,
    Map<String, dynamic>? profileData,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? emailVerified,
    String? status,
    String? assignedAgentId,
  }) {
    return Student(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      country: country ?? this.country,
      preferredDestination: preferredDestination ?? this.preferredDestination,
      preferredDegreeLevel: preferredDegreeLevel ?? this.preferredDegreeLevel,
      preferredIntake: preferredIntake ?? this.preferredIntake,
      profileData: profileData ?? this.profileData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      emailVerified: emailVerified ?? this.emailVerified,
      status: status ?? this.status,
      assignedAgentId: assignedAgentId ?? this.assignedAgentId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Student &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ email.hashCode;

  @override
  String toString() => 'Student(id: $id, email: $email, name: $fullName)';
}
