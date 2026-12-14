import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../nutrition/domain/nutrition_calculator.dart';
import '../domain/dietary_restriction.dart';
import 'profile_form_state.dart';
import 'profile_providers.dart';

/// First-run five-step dietary profile setup with modern UI.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  final _name = TextEditingController();
  final _allergy = TextEditingController();
  int _page = 0;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    _name.dispose();
    _allergy.dispose();
    super.dispose();
  }

  void _update({
    String? displayName,
    int? age,
    String? sex,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
    List<DietaryRestriction>? restrictions,
    List<String>? allergies,
    double? calorieGoal,
    double? proteinPercent,
    double? carbsPercent,
  }) {
    final form = ref.read(onboardingFormProvider);
    final nextProtein = proteinPercent ?? form.proteinPercent;
    final nextCarbs = carbsPercent ?? form.carbsPercent;
    ref.read(onboardingFormProvider.notifier).update(
          form.copyWith(
            displayName: displayName,
            age: age,
            sex: sex,
            heightCm: heightCm,
            weightKg: weightKg,
            activityLevel: activityLevel,
            restrictions: restrictions,
            allergies: allergies,
            calorieGoal: calorieGoal,
            proteinPercent: proteinPercent,
            carbsPercent: carbsPercent,
            fatPercent: proteinPercent != null || carbsPercent != null
                ? (100 - nextProtein - nextCarbs)
                : null,
          ),
        );
  }

  bool get _valid {
    final form = ref.watch(onboardingFormProvider);
    if (_page == 0) return form.displayName.trim().isNotEmpty;
    if (_page == 3) {
      return form.calorieGoal >= 1000 && form.calorieGoal <= 6000;
    }
    return form.validate() == null;
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileControllerProvider.notifier)
          .save(ref.read(onboardingFormProvider));
      if (mounted) context.go('/dashboard');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next() {
    if (_page < 4) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(onboardingFormProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    const stepTitles = [
      ('About You', 'Help us customize your nutritional targets'),
      ('Dietary Preferences', 'Choose any diet style you follow'),
      ('Allergies & Sensitivities', 'Keep your meal suggestions safe'),
      ('Goals & Macros', 'Set your daily energy and macro targets'),
      ('Summary & Review', 'Verify your personalized profile'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Profile'),
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              // Step Progress Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Step ${_page + 1} of 5',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                          ),
                        ),
                        Text(
                          '${((_page + 1) * 20)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_page + 1) / 5,
                        minHeight: 6,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      stepTitles[_page].$1,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stepTitles[_page].$2,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 16),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    _aboutYou(form, theme),
                    _restrictions(form, theme),
                    _allergies(form, theme),
                    _goals(form, theme),
                    _summary(form, theme),
                  ],
                ),
              ),
              // Navigation Buttons Footer
              Container(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(color: colorScheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    if (_page > 0)
                      OutlinedButton.icon(
                        onPressed: () => _controller.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                        ),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Back'),
                      ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _valid && !_saving ? _next : null,
                      icon: _saving
                          ? const SizedBox.shrink()
                          : Icon(
                              _page == 4 ? Icons.check : Icons.arrow_forward,
                              size: 18,
                            ),
                      label: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_page == 4 ? 'Finish Setup' : 'Continue'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aboutYou(ProfileFormState form, ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        TextField(
          controller: _name,
          decoration: const InputDecoration(
            labelText: 'Display Name *',
            hintText: 'e.g. Michael',
            prefixIcon: Icon(Icons.person_outline),
          ),
          onChanged: (value) => _update(displayName: value),
        ),
        const SizedBox(height: 14),
        TextField(
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Age (optional)',
            hintText: 'e.g. 28',
            prefixIcon: Icon(Icons.cake_outlined),
          ),
          onChanged: (value) => _update(age: int.tryParse(value)),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: form.sex,
          decoration: const InputDecoration(
            labelText: 'Biological Sex',
            prefixIcon: Icon(Icons.transgender_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'female', child: Text('Female')),
            DropdownMenuItem(value: 'male', child: Text('Male')),
            DropdownMenuItem(value: 'other', child: Text('Other / Prefer not to say')),
          ],
          onChanged: (value) => _update(sex: value),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextField(
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Height',
                  hintText: '175',
                  suffixText: 'cm',
                  prefixIcon: Icon(Icons.height),
                ),
                onChanged: (value) =>
                    _update(heightCm: double.tryParse(value)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Weight',
                  hintText: '70',
                  suffixText: 'kg',
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                ),
                onChanged: (value) =>
                    _update(weightKg: double.tryParse(value)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: form.activityLevel,
          decoration: const InputDecoration(
            labelText: 'Activity Level',
            prefixIcon: Icon(Icons.directions_run),
          ),
          items: const [
            DropdownMenuItem(value: 'sedentary', child: Text('Sedentary (desk job)')),
            DropdownMenuItem(value: 'light', child: Text('Light (1-3 days/week)')),
            DropdownMenuItem(value: 'moderate', child: Text('Moderate (3-5 days/week)')),
            DropdownMenuItem(value: 'very_active', child: Text('Very Active (6-7 days/week)')),
          ],
          onChanged: (value) => _update(activityLevel: value),
        ),
      ],
    );
  }

  Widget _restrictions(ProfileFormState form, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        Text(
          'Select all that apply to you:',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: DietaryRestriction.values.map((restriction) {
            final selected = form.restrictions.contains(restriction);
            return FilterChip(
              avatar: selected
                  ? const Icon(Icons.check, size: 16)
                  : null,
              label: Text(restriction.displayLabel),
              selected: selected,
              selectedColor: colorScheme.primaryContainer,
              checkmarkColor: colorScheme.onPrimaryContainer,
              onSelected: (value) {
                final restrictions =
                    List<DietaryRestriction>.from(form.restrictions);
                value
                    ? restrictions.add(restriction)
                    : restrictions.remove(restriction);
                _update(restrictions: restrictions);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _allergies(ProfileFormState form, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    const common = [
      'peanuts',
      'tree nuts',
      'shellfish',
      'eggs',
      'soy',
      'sesame',
      'fish',
      'milk',
      'gluten',
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        Text(
          'Common Allergens (tap to add):',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: common.map((allergy) {
            final alreadyAdded = form.allergies.contains(allergy);
            return ActionChip(
              avatar: Icon(
                alreadyAdded ? Icons.check : Icons.add,
                size: 16,
                color: alreadyAdded ? colorScheme.primary : null,
              ),
              label: Text(allergy),
              onPressed: () {
                if (!alreadyAdded) {
                  _update(allergies: [...form.allergies, allergy]);
                }
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _allergy,
          decoration: InputDecoration(
            labelText: 'Add Other Allergy',
            hintText: 'Type and press enter',
            prefixIcon: const Icon(Icons.warning_amber_rounded),
            suffixIcon: IconButton(
              icon: const Icon(Icons.add_circle),
              onPressed: () {
                final normalized = _allergy.text.trim().toLowerCase();
                if (normalized.isNotEmpty) {
                  _update(allergies: {...form.allergies, normalized}.toList());
                  _allergy.clear();
                }
              },
            ),
          ),
          onSubmitted: (value) {
            final normalized = value.trim().toLowerCase();
            if (normalized.isNotEmpty) {
              _update(allergies: {...form.allergies, normalized}.toList());
              _allergy.clear();
            }
          },
        ),
        if (form.allergies.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'Your Selected Allergies:',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: form.allergies.map((allergy) {
              return InputChip(
                label: Text(allergy),
                deleteIconColor: colorScheme.error,
                onDeleted: () {
                  final allergies = List<String>.from(form.allergies)
                    ..remove(allergy);
                  _update(allergies: allergies);
                },
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _goals(ProfileFormState form, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final proteinG = (form.calorieGoal * form.proteinPercent / 100 / 4).round();
    final carbsG = (form.calorieGoal * form.carbsPercent / 100 / 4).round();
    final fatG = (form.calorieGoal * form.fatPercent / 100 / 9).round();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        // Daily Calorie Goal Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department,
                            color: AppColors.calories),
                        const SizedBox(width: 8),
                        Text(
                          'Daily Calorie Target',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${form.calorieGoal.round()} kcal',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Slider(
                  min: 1000,
                  max: 6000,
                  divisions: 50,
                  value: form.calorieGoal,
                  onChanged: (value) => _update(calorieGoal: value),
                ),
                if (form.weightKg != null &&
                    form.heightCm != null &&
                    form.age != null)
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        final suggested = NutritionCalculator.suggestCalorieGoal(
                          weightKg: form.weightKg!,
                          heightCm: form.heightCm!,
                          age: form.age!,
                          sex: form.sex ?? 'other',
                          activityLevel: form.activityLevel,
                        );
                        _update(
                          calorieGoal: suggested.clamp(1000, 6000).toDouble(),
                        );
                      },
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('Calculate suggestion for me'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Macro Distribution Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Macronutrient Ratio',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                // Live preview pills
                Row(
                  children: [
                    Expanded(
                      child: _MacroGoalPill(
                        title: 'Protein',
                        percent: form.proteinPercent.round(),
                        grams: proteinG,
                        color: AppColors.protein,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MacroGoalPill(
                        title: 'Carbs',
                        percent: form.carbsPercent.round(),
                        grams: carbsG,
                        color: AppColors.carbs,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MacroGoalPill(
                        title: 'Fat',
                        percent: form.fatPercent.round(),
                        grams: fatG,
                        color: AppColors.fat,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Protein: ${form.proteinPercent.round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  min: 10,
                  max: 60,
                  value: form.proteinPercent,
                  activeColor: AppColors.protein,
                  onChanged: (value) => _update(proteinPercent: value),
                ),
                Text(
                  'Carbs: ${form.carbsPercent.round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  min: 20,
                  max: 70,
                  value: form.carbsPercent,
                  activeColor: AppColors.carbs,
                  onChanged: (value) => _update(carbsPercent: value),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _summary(ProfileFormState form, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final proteinG = (form.calorieGoal * form.proteinPercent / 100 / 4).round();
    final carbsG = (form.calorieGoal * form.carbsPercent / 100 / 4).round();
    final fatG = (form.calorieGoal * form.fatPercent / 100 / 9).round();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        // Profile Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      form.displayName.trim().isNotEmpty
                          ? form.displayName.trim()[0].toUpperCase()
                          : 'U',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        form.displayName.trim(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Target: ${form.calorieGoal.round()} kcal/day',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Macros Target Cards
        Row(
          children: [
            Expanded(
              child: _SummaryStatCard(
                label: 'Protein',
                value: '${proteinG}g',
                sub: '${form.proteinPercent.round()}%',
                color: AppColors.protein,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryStatCard(
                label: 'Carbs',
                value: '${carbsG}g',
                sub: '${form.carbsPercent.round()}%',
                color: AppColors.carbs,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryStatCard(
                label: 'Fat',
                value: '${fatG}g',
                sub: '${form.fatPercent.round()}%',
                color: AppColors.fat,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Preferences & Allergies Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferences & Allergies',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.restaurant, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Diet: ${form.restrictions.isEmpty ? 'None' : form.restrictions.map((r) => r.displayLabel).join(', ')}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.shield_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Allergies: ${form.allergies.isEmpty ? 'None' : form.allergies.join(', ')}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Disclaimer Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 20, color: colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'General nutrition guidance, not medical advice.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MacroGoalPill extends StatelessWidget {
  const _MacroGoalPill({
    required this.title,
    required this.percent,
    required this.grams,
    required this.color,
  });

  final String title;
  final int percent;
  final int grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${grams}g',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '$percent%',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
  });

  final String label;
  final String value;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              sub,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
