import 'package:material_ui/material_ui.dart';

import '../services/achievement_service.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import 'achievements_provider.dart';
import 'auth_provider.dart';
import 'profile_provider.dart';

/// Holds the application's state controllers.
class AppState {
  AppState({ApiClient? apiClient}) : this._(apiClient ?? InMemoryApiClient());

  AppState._(ApiClient client)
      : auth = AuthProvider(AuthService(client)),
        profile = ProfileProvider(ProfileService(client)),
        achievements = AchievementsProvider(AchievementService(client));

  final AuthProvider auth;
  final ProfileProvider profile;
  final AchievementsProvider achievements;
}

/// Exposes [AppState] to the widget tree without external state packages.
class AppStateScope extends InheritedWidget {
  const AppStateScope({
    super.key,
    required this.state,
    required super.child,
  });

  final AppState state;

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.state;
  }

  @override
  bool updateShouldNotify(AppStateScope oldWidget) => state != oldWidget.state;
}
