import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/responsive_scaffold.dart';

/// Form screen to create or edit an achievement via the Node.js API.
///
/// Preserves all entered controller values whenever validation or saving fails.
class AddAchievementScreen extends StatefulWidget {
  const AddAchievementScreen({super.key, this.initialAchievement});

  final Achievement? initialAchievement;

  @override
  State<AddAchievementScreen> createState() => _AddAchievementScreenState();
}

class _AddAchievementScreenState extends State<AddAchievementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController();
  final _organizationController = TextEditingController();
  final _outcomesController = TextEditingController();
  final _customSkillController = TextEditingController();

  AchievementCategory _category = AchievementCategory.technical;
  final Set<String> _selectedSkills = {'Programming'};
  final List<String> _availableSkills = [
    'Programming',
    'System Design',
    'Communication',
    'Leadership',
    'Teamwork',
    'Research',
    'Problem Solving',
    'Technical Writing',
  ];
  bool _isSaving = false;

  bool get _isEditing => widget.initialAchievement != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAchievement;
    if (initial != null) {
      _titleController.text = initial.title;
      _descriptionController.text = initial.description;
      _dateController.text = initial.achievedOn;
      _category = initial.category;
      _organizationController.text = initial.organization;
      _outcomesController.text = initial.outcomes;
      _selectedSkills
        ..clear()
        ..addAll(initial.skills);
      for (final skill in initial.skills) {
        if (!_availableSkills.contains(skill)) {
          _availableSkills.add(skill);
        }
      }
    } else {
      _dateController.text = _formatDate(DateTime.now());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _organizationController.dispose();
    _outcomesController.dispose();
    _customSkillController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_dateController.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dateController.text = _formatDate(picked));
    }
  }

  void _addCustomSkill() {
    final raw = _customSkillController.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      if (!_availableSkills.contains(raw)) {
        _availableSkills.add(raw);
      }
      _selectedSkills.add(raw);
      _customSkillController.clear();
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final provider = AppStateScope.of(context).achievements;
    final initial = widget.initialAchievement;

    final result = initial != null
        ? await provider.updateAchievement(initial.id, {
            'title': _titleController.text.trim(),
            'description': _descriptionController.text.trim(),
            'achievedOn': _dateController.text.trim(),
            'category': _category.value,
            'organization': _organizationController.text.trim(),
            'skills': _selectedSkills.toList(),
            'outcomes': _outcomesController.text.trim(),
          })
        : await provider.addAchievement(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            achievedOn: _dateController.text.trim(),
            category: _category,
            organization: _organizationController.text.trim(),
            skills: _selectedSkills.toList(),
            outcomes: _outcomesController.text.trim(),
          );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result != null) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final provider = AppStateScope.of(context).achievements;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Achievement' : 'Add Achievement'),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 640,
          child: ListenableBuilder(
            listenable: provider,
            builder: (context, _) {
              return SingleChildScrollView(
                padding: AppSpacing.pagePadding(context),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (provider.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: colors.error,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  provider.errorMessage!,
                                  style: TextStyle(
                                    color: colors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      TextFormField(
                        controller: _titleController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Title *',
                          hintText: 'e.g. Launched WinTrack v1 API',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 3) {
                            return 'Enter a title (at least 3 characters).';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'What did you build, lead, or accomplish?',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _dateController,
                              decoration: InputDecoration(
                                labelText: 'Date (YYYY-MM-DD) *',
                                suffixIcon: IconButton(
                                  tooltip: 'Pick date',
                                  onPressed: _pickDate,
                                  icon: const Icon(
                                    Icons.calendar_today_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                final v = value?.trim() ?? '';
                                if (!RegExp(r'^\d{4}-\d{2}-\d{2}$')
                                    .hasMatch(v)) {
                                  return 'Use YYYY-MM-DD format.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: DropdownButtonFormField<AchievementCategory>(
                              initialValue: _category,
                              decoration: const InputDecoration(
                                labelText: 'Category *',
                              ),
                              items: [
                                for (final cat in AchievementCategory.values)
                                  DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat.label),
                                  ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _category = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _organizationController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Organization',
                          hintText: 'Company, university, or team',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Skills',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final skill in _availableSkills)
                            FilterChip(
                              label: Text(skill),
                              selected: _selectedSkills.contains(skill),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedSkills.add(skill);
                                  } else {
                                    _selectedSkills.remove(skill);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _customSkillController,
                              decoration: const InputDecoration(
                                labelText: 'Add custom skill',
                                hintText: 'e.g. Flutter, SQLite',
                              ),
                              onSubmitted: (_) => _addCustomSkill(),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton(
                            onPressed: _addCustomSkill,
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _outcomesController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Measurable outcomes *',
                          hintText:
                              'e.g. Cut API latency by 40% across 12 endpoints',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Describe at least one measurable outcome.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : _submit,
                        icon: const Icon(Icons.save_outlined),
                        label: Text(
                          _isSaving
                              ? 'Saving...'
                              : (_isEditing
                                  ? 'Save Changes'
                                  : 'Save Achievement'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
