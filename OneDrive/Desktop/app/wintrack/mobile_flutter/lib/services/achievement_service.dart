import '../models/achievement.dart';
import 'api_client.dart';

/// Create and retrieve service for WinTrack achievements.
class AchievementService {
  AchievementService(this._client);

  final ApiClient _client;

  Future<List<Achievement>> listAchievements() async {
    final data = await _client.get('/api/achievements');
    final rawItems = (data['items'] as List<dynamic>?) ?? const [];
    return rawItems
        .map((e) => Achievement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Achievement> getAchievement(String id) async {
    final data = await _client.get('/api/achievements/$id');
    return Achievement.fromJson(data['item'] as Map<String, dynamic>);
  }

  Future<Achievement> createAchievement({
    required String title,
    required String achievedOn,
    String description = '',
    AchievementCategory category = AchievementCategory.other,
    String organization = '',
    List<String> skills = const [],
    String outcomes = '',
    List<String> evidenceReferences = const [],
  }) async {
    final data = await _client.post(
      '/api/achievements',
      body: {
        'title': title,
        'achievedOn': achievedOn,
        'description': description,
        'category': category.value,
        'organization': organization,
        'skills': skills,
        'outcomes': outcomes,
        'evidenceReferences': evidenceReferences,
      },
    );
    return Achievement.fromJson(data['item'] as Map<String, dynamic>);
  }

  Future<Achievement> updateAchievement(
    String id,
    Map<String, dynamic> patch,
  ) async {
    final data = await _client.patch('/api/achievements/$id', body: patch);
    return Achievement.fromJson(data['item'] as Map<String, dynamic>);
  }

  Future<void> deleteAchievement(String id) {
    return _client.delete('/api/achievements/$id');
  }
}
