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
  bool _showArchived = false;
  bool _isLoading = false;
  String? _errorMessage;

  List<Achievement> get items => _items;
  AchievementCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get showArchived => _showArchived;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalCount => _items.where((i) => !i.isArchived).length;

  int get recordsWithEvidenceCount => _items
      .where((i) => !i.isArchived && i.evidenceReferences.isNotEmpty)
      .length;

  int get uniqueSkillsCount {
    final skills = <String>{};
    for (final item in _items) {
      if (!item.isArchived) {
        skills.addAll(item.skills);
      }
    }
    return skills.length;
  }

  List<Achievement> get recentAccomplishments {
    final active = _items.where((i) => !i.isArchived).toList()
      ..sort((a, b) => b.achievedOn.compareTo(a.achievedOn));
    return active.take(3).toList();
  }

  Achievement? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<Achievement> get filteredItems {
    return _items.where((item) {
      if (!_showArchived && item.isArchived) {
        return false;
      }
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

  void setShowArchived(bool value) {
    _showArchived = value;
    notifyListeners();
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

  Future<Achievement?> updateAchievement(
    String id,
    Map<String, dynamic> patch,
  ) async {
    _errorMessage = null;
    try {
      final updated = await _service.updateAchievement(id, patch);
      _items = [
        for (final item in _items) item.id == id ? updated : item,
      ];
      notifyListeners();
      return updated;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> toggleArchive(Achievement achievement) async {
    final updated = await updateAchievement(
      achievement.id,
      {'isArchived': !achievement.isArchived},
    );
    return updated != null;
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
