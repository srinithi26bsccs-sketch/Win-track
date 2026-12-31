import '../models/achievement.dart';
import 'api_client.dart';

/// CRUD service for WinTrack achievements.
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

  Future<Achievement> createAchievement({
    required String title,
    required String achievedOn,
    String description = '',
    AchievementCategory category = AchievementCategory.other,
    String organization = '',
    String outcomes = '',
  }) async {
    final data = await _client.post(
      '/api/achievements',
      body: {
        'title': title,
        'achievedOn': achievedOn,
        'description': description,
        'category': category.value,
        'organization': organization,
        'outcomes': outcomes,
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
