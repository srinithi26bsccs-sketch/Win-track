/// Skill tag attached to one or more achievements.
class Skill {
  const Skill({
    required this.id,
    required this.name,
    this.isBuiltIn = false,
  });

  final String id;
  final String name;
  final bool isBuiltIn;

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as String,
      name: json['name'] as String,
      isBuiltIn: (json['isBuiltIn'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isBuiltIn': isBuiltIn,
      };
}
