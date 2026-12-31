/// Categories supported by the WinTrack API.
enum AchievementCategory {
  academic('academic', 'Academic'),
  technical('technical', 'Technical'),
  leadership('leadership', 'Leadership'),
  project('project', 'Project'),
  award('award', 'Award'),
  certification('certification', 'Certification'),
  community('community', 'Community'),
  work('work', 'Work'),
  other('other', 'Other');

  const AchievementCategory(this.value, this.label);

  final String value;
  final String label;

  static AchievementCategory fromValue(String? raw) {
    return AchievementCategory.values.firstWhere(
      (c) => c.value == raw,
      orElse: () => AchievementCategory.other,
    );
  }
}

/// Core career achievement record with skills, outcomes, evidence references,
/// owner ID, and audit timestamps.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.achievedOn,
    this.ownerId = '',
    this.description = '',
    this.category = AchievementCategory.other,
    this.organization = '',
    this.skills = const [],
    this.outcomes = '',
    this.evidenceReferences = const [],
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String title;
  final String achievedOn;
  final String description;
  final AchievementCategory category;
  final String organization;
  final List<String> skills;
  final String outcomes;
  final List<String> evidenceReferences;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      ownerId: (json['ownerId'] as String?) ?? '',
      title: json['title'] as String,
      achievedOn: json['achievedOn'] as String,
      description: (json['description'] as String?) ?? '',
      category: AchievementCategory.fromValue(json['category'] as String?),
      organization: (json['organization'] as String?) ?? '',
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      outcomes: (json['outcomes'] as String?) ?? '',
      evidenceReferences: (json['evidenceReferences'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isArchived: (json['isArchived'] as bool?) ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'achievedOn': achievedOn,
      'description': description,
      'category': category.value,
      'organization': organization,
      'skills': skills,
      'outcomes': outcomes,
      'evidenceReferences': evidenceReferences,
      'isArchived': isArchived,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  Achievement copyWith({
    String? id,
    String? ownerId,
    String? title,
    String? achievedOn,
    String? description,
    AchievementCategory? category,
    String? organization,
    List<String>? skills,
    String? outcomes,
    List<String>? evidenceReferences,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Achievement(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      achievedOn: achievedOn ?? this.achievedOn,
      description: description ?? this.description,
      category: category ?? this.category,
      organization: organization ?? this.organization,
      skills: skills ?? this.skills,
      outcomes: outcomes ?? this.outcomes,
      evidenceReferences: evidenceReferences ?? this.evidenceReferences,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
