import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ai_disclaimer.dart';
import '../domain/snack_alternative.dart';
import 'discover_controller.dart';

final discoverControllerProvider =
AsyncNotifierProvider.new(DiscoverController.new);

/// Healthy snack search and discovery experience with modern card UI.
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _scheduleSearch(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(discoverControllerProvider.notifier).search(trimmed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(discoverControllerProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    const quickSnacks = [
      ('Potato chips', '🍟'),
      ('Chocolate bar', '🍫'),
      ('Cookies', '🍪'),
      ('Ice cream', '🍦'),
      ('Popcorn', '🍿'),
      ('French fries', '🥔'),
    ];

    final quickChips = [];
    for (final snack in quickSnacks) {
      quickChips.add(
        ActionChip(
          avatar: Text(snack.$2, style: const TextStyle(fontSize: 14)),
          label: Text(snack.$1),
          onPressed: () {
            _search.text = snack.$1;
            setState(() {});
            ref.read(discoverControllerProvider.notifier).search(snack.$1);
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Healthy Discoveries'),
        actions: [
          IconButton(
            tooltip: 'Open Food Facts Database',
            icon: const Icon(Icons.travel_explore),
            onPressed: () => context.go('/open-food-facts'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              Card(
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.travel_explore,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: const Text(
                    'Open Food Facts Search',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Lookup products, nutrients & barcodes per 100g',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/open-food-facts'),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: 'What snack are you craving?',
                  hintText: 'e.g. Potato chips or chocolate',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                  )
                      : null,
                ),
                onChanged: (value) {
                  setState(() {});
                  _scheduleSearch(value);
                },
                onSubmitted: (value) {
                  final trimmed = value.trim();
                  if (trimmed.isNotEmpty) {
                    ref.read(discoverControllerProvider.notifier).search(trimmed);
                  }
                },
              ),
              const SizedBox(height: 12),
              Text(
                'Quick ideas:',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.from(quickChips),
              ),
              const SizedBox(height: 20),
              state.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Finding nutritious alternatives...'),
                      ],
                    ),
                  ),
                ),
                error: (error, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          error.toString(),
                          style: TextStyle(color: colorScheme.error),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            final query = _search.text.trim().isNotEmpty
                                ? _search.text.trim()
                                : 'Potato chips';
                            ref
                                .read(discoverControllerProvider.notifier)
                                .search(query);
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (alternatives) {
                  if (alternatives.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              size: 52,
                              color: colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Search for any snack to get smart healthy swaps',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Healthier Alternatives (${alternatives.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: alternatives.length,
                        separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final alt = alternatives[index];
                          return _VibrantAlternativeCard(
                            alternative: alt,
                            index: index,
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              const AiDisclaimer(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _VibrantAlternativeCard extends StatelessWidget {
  const _VibrantAlternativeCard({
    required this.alternative,
    required this.index,
  });

  final SnackAlternative alternative;
  final int index;

  (Color, Color, Color) _resolvePalette(String text, int idx) {
    final lower = text.toLowerCase();
    if (lower.contains('popcorn') ||
        lower.contains('chip') ||
        lower.contains('crisp') ||
        lower.contains('potato')) {
      return (
      const Color(0xFFD9A65A),
      const Color(0xFFE7C182),
      const Color(0xFFFAF6EE),
      );
    }
    if (lower.contains('chickpea') ||
        lower.contains('edamame') ||
        lower.contains('green') ||
        lower.contains('veggie')) {
      return (
      const Color(0xFF6FA894),
      const Color(0xFF93C2B0),
      const Color(0xFFF1F7F4),
      );
    }
    if (lower.contains('berry') ||
        lower.contains('apple') ||
        lower.contains('fruit') ||
        lower.contains('chocolate')) {
      return (
      const Color(0xFFD68AA8),
      const Color(0xFFE4ADC3),
      const Color(0xFFFAF2F6),
      );
    }

    return switch (idx % 4) {
      0 => (
      const Color(0xFF6FA894),
      const Color(0xFF93C2B0),
      const Color(0xFFF1F7F4),
      ),
      1 => (
      const Color(0xFF6FA0C4),
      const Color(0xFF94BCD8),
      const Color(0xFFF1F6FA),
      ),
      2 => (
      const Color(0xFF9A89C4),
      const Color(0xFFB5A7D6),
      const Color(0xFFF5F3FA),
      ),
      _ => (
      const Color(0xFFE08E6D),
      const Color(0xFFEBB086),
      const Color(0xFFFAF3EF),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (primaryAccent, secondaryAccent, softTint) = _resolvePalette(
      '${alternative.name} ${alternative.whyBetter}',
      index,
    );

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            softTint.withValues(alpha: 0.55),
            colorScheme.surface,
          ],
        ),
        border: Border.all(
          color: primaryAccent.withValues(alpha: 0.24),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryAccent.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [primaryAccent, secondaryAccent],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [primaryAccent, secondaryAccent],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: primaryAccent.withValues(alpha: 0.16),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  alternative.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryAccent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    alternative.whyBetter,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: primaryAccent,
                                    ),
                                  ),
                                ),
                                if (alternative.prepTip.trim().isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Tip: ${alternative.prepTip}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(
                        height: 1,
                        color: primaryAccent.withValues(alpha: 0.18),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [primaryAccent, secondaryAccent],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${alternative.nutritionPer100g.calories.round()} kcal / 100g',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.protein.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${alternative.nutritionPer100g.proteinG.round()}g P',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.protein.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.carbs.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${alternative.nutritionPer100g.carbsG.round()}g C',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.carbs.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.fat.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${alternative.nutritionPer100g.fatG.round()}g F',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.fat.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}