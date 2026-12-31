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

/// Core career achievement record.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.achievedOn,
    this.description = '',
    this.category = AchievementCategory.other,
    this.organization = '',
    this.outcomes = '',
    this.skills = const [],
    this.isArchived = false,
  });

  final String id;
  final String title;
  final String achievedOn;
  final String description;
  final AchievementCategory category;
  final String organization;
  final String outcomes;
  final List<String> skills;
  final bool isArchived;

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      achievedOn: json['achievedOn'] as String,
      description: (json['description'] as String?) ?? '',
      category: AchievementCategory.fromValue(json['category'] as String?),
      organization: (json['organization'] as String?) ?? '',
      outcomes: (json['outcomes'] as String?) ?? '',
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isArchived: (json['isArchived'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'achievedOn': achievedOn,
      'description': description,
      'category': category.value,
      'organization': organization,
      'outcomes': outcomes,
      'skills': skills,
      'isArchived': isArchived,
    };
  }

  Achievement copyWith({
    String? id,
    String? title,
    String? achievedOn,
    String? description,
    AchievementCategory? category,
    String? organization,
    String? outcomes,
    List<String>? skills,
    bool? isArchived,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      achievedOn: achievedOn ?? this.achievedOn,
      description: description ?? this.description,
      category: category ?? this.category,
      organization: organization ?? this.organization,
      outcomes: outcomes ?? this.outcomes,
      skills: skills ?? this.skills,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
