enum ProfileRoleType {
  student('student', 'Student'),
  professional('professional', 'Professional');

  const ProfileRoleType(this.value, this.label);

  final String value;
  final String label;

  static ProfileRoleType fromValue(String? raw) {
    return ProfileRoleType.values.firstWhere(
      (r) => r.value == raw,
      orElse: () => ProfileRoleType.student,
    );
  }
}

/// Student or professional career profile for the signed-in WinTrack user.
class UserProfile {
  const UserProfile({
    this.userId = '',
    this.roleType = ProfileRoleType.student,
    this.headline = '',
    this.organization = '',
    this.departmentOrRole = '',
    this.location = '',
    this.bio = '',
    this.graduationOrExperience = '',
  });

  final String userId;
  final ProfileRoleType roleType;
  final String headline;
  final String organization;
  final String departmentOrRole;
  final String location;
  final String bio;
  final String graduationOrExperience;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: (json['userId'] as String?) ?? '',
      roleType: ProfileRoleType.fromValue(json['roleType'] as String?),
      headline: (json['headline'] as String?) ?? '',
      organization: (json['organization'] as String?) ?? '',
      departmentOrRole: (json['departmentOrRole'] as String?) ?? '',
      location: (json['location'] as String?) ?? '',
      bio: (json['bio'] as String?) ?? '',
      graduationOrExperience:
          (json['graduationOrExperience'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roleType': roleType.value,
      'headline': headline,
      'organization': organization,
      'departmentOrRole': departmentOrRole,
      'location': location,
      'bio': bio,
      'graduationOrExperience': graduationOrExperience,
    };
  }

  UserProfile copyWith({
    String? userId,
    ProfileRoleType? roleType,
    String? headline,
    String? organization,
    String? departmentOrRole,
    String? location,
    String? bio,
    String? graduationOrExperience,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      roleType: roleType ?? this.roleType,
      headline: headline ?? this.headline,
      organization: organization ?? this.organization,
      departmentOrRole: departmentOrRole ?? this.departmentOrRole,
      location: location ?? this.location,
      bio: bio ?? this.bio,
      graduationOrExperience:
          graduationOrExperience ?? this.graduationOrExperience,
    );
  }
}
