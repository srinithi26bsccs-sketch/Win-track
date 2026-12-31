import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/api_client.dart';
import '../services/profile_service.dart';

/// Reactive state controller for the signed-in user's career profile.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._service);

  final ProfileService _service;

  UserProfile _profile = const UserProfile();
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  UserProfile get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _service.fetchMyProfile();
    } catch (error) {
      _errorMessage = error is ApiException ? error.message : error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile(UserProfile updated) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _service.updateMyProfile(updated);
      return true;
    } catch (error) {
      _errorMessage = error is ApiException ? error.message : error.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clear() {
    _profile = const UserProfile();
    _errorMessage = null;
    notifyListeners();
  }
}
