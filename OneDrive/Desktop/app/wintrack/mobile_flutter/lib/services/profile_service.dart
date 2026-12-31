import '../models/user_profile.dart';
import 'api_client.dart';

/// Fetches and updates the signed-in user's career profile via Node.js.
class ProfileService {
  ProfileService(this._client);

  final ApiClient _client;

  Future<UserProfile> fetchMyProfile() async {
    final data = await _client.get('/api/profiles/me');
    return UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
  }

  Future<UserProfile> updateMyProfile(UserProfile profile) async {
    final data = await _client.put('/api/profiles/me', body: profile.toJson());
    return UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
  }
}
