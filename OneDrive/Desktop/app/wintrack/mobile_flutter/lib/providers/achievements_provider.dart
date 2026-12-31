import 'package:flutter/foundation.dart';

import '../models/achievement.dart';
import '../services/achievement_service.dart';

/// Reactive state controller for the achievements list and active filters.
class AchievementsProvider extends ChangeNotifier {
  AchievementsProvider(this._service);

  final AchievementService _service;

  List<Achievement> _items = const [];
  AchievementCategory? _selectedCategory;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<Achievement> get items => _items;
  AchievementCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalCount => _items.length;

  List<Achievement> get filteredItems {
    return _items.where((item) {
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return item.title.toLowerCase().contains(q) ||
            item.organization.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  void setCategoryFilter(AchievementCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  Future<void> loadAchievements() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _service.listAchievements();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Achievement?> addAchievement({
    required String title,
    required String achievedOn,
    String description = '',
    AchievementCategory category = AchievementCategory.other,
    String organization = '',
    List<String> skills = const [],
    String outcomes = '',
    List<String> evidenceReferences = const [],
  }) async {
    _errorMessage = null;
    try {
      final created = await _service.createAchievement(
        title: title,
        achievedOn: achievedOn,
        description: description,
        category: category,
        organization: organization,
        skills: skills,
        outcomes: outcomes,
        evidenceReferences: evidenceReferences,
      );
      _items = [created, ..._items];
      notifyListeners();
      return created;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> removeAchievement(String id) async {
    _errorMessage = null;
    try {
      await _service.deleteAchievement(id);
      _items = _items.where((item) => item.id != id).toList();
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }
}
