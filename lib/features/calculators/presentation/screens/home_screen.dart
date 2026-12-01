import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/calculator_category.dart';
import '../../domain/calculator_definition.dart';
import '../../domain/calculator_registry.dart';
import '../providers/app_providers.dart';
import '../widgets/calculator_card.dart';
import '../widgets/vaidya_logo.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _homeQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCalculator(String id) {
    context.push('/calculator/$id');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final favourites = ref.watch(favouritesProvider);
    final recentIds = ref.watch(recentCalculatorsProvider);

    final recentCalcs = recentIds
        .map(CalculatorRegistry.findById)
        .whereType<CalculatorDefinition>()
        .toList(growable: false);
    final favCalcs = favourites
        .map(CalculatorRegistry.findById)
        .whereType<CalculatorDefinition>()
        .toList(growable: false);

    final searchResults = _homeQuery.trim().isEmpty
        ? const <CalculatorDefinition>[]
        : CalculatorRegistry.search(_homeQuery);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Cobalt-to-Cyan Liquid Header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0E1B30),
                          Color(0xFF14315B),
                          Color(0xFF0E538C),
                        ],
                      )
                    : AppColors.liquidGradient,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryNavy.withValues(
                      alpha: isDark ? 0.35 : 0.16,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                MediaQuery.paddingOf(context).top + 14,
                AppSpacing.md,
                AppSpacing.md + 6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: VaidyaLogo(
                          iconSize: 38,
                          onDarkHeader: true,
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.go('/settings'),
                        tooltip: 'Settings',
                        icon: const Icon(
                          Icons.tune_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Namaskar, Doctor.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (value) => setState(() => _homeQuery = value),
                      textInputAction: TextInputAction.search,
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Search calculators, formulas...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _homeQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _homeQuery = '');
                                },
                                icon: const Icon(Icons.close, size: 18),
                              )
                            : null,
                        filled: true,
                        fillColor: isDark
                            ? AppColors.surfaceSubtleDark
                            : AppColors.cardLight,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(
                            color: AppColors.liquidBrightCyan,
                            width: 1.6,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Live Search Results (when user types on Home)
          if (_homeQuery.trim().isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Search Results (${searchResults.length})',
                      style: theme.textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(calculatorSearchQueryProvider.notifier).state =
                            _homeQuery;
                        ref
                            .read(selectedCategoryFilterProvider.notifier)
                            .state = null;
                        context.go('/calculators');
                      },
                      child: const Text('View in directory'),
                    ),
                  ],
                ),
              ),
            ),
            if (searchResults.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'No calculators match "$_homeQuery". Try searching by abbreviation (e.g. eGFR, QTc, FENa) or clinical term.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  104 + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverList.separated(
                  itemCount: searchResults.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final calc = searchResults[index];
                    return CalculatorCard(
                      calculator: calc,
                      isFavourite: favourites.contains(calc.id),
                      onTap: () => _openCalculator(calc.id),
                      onToggleFavourite: () =>
                          ref.read(favouritesProvider.notifier).toggle(calc.id),
                    );
                  },
                ),
              ),
          ] else ...[
            // Favourites (replaces Quick Access; displays bookmarked tools directly)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Favourites',
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (favCalcs.isNotEmpty)
                      TextButton(
                        onPressed: () => context.go('/favourites'),
                        child: Text('Manage (${favCalcs.length})'),
                      )
                    else
                      Flexible(
                        child: Text(
                          '${CalculatorRegistry.all.length} clinical tools',
                          style: theme.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (favCalcs.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.surfaceSubtleDark
                                      : AppColors.medicalTealSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.bookmark_add_outlined,
                                  size: 22,
                                  color: isDark
                                      ? AppColors.medicalTealDark
                                      : AppColors.primaryNavy,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pin Your Go-To Calculators',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Tag any calculator as a favourite to display it here for instant bedside access.',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton(
                              onPressed: () {
                                ref
                                    .read(selectedCategoryFilterProvider.notifier)
                                    .state = null;
                                ref
                                    .read(calculatorSearchQueryProvider.notifier)
                                    .state = '';
                                context.go('/calculators');
                              },
                              child: const Text('Browse'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final calc = favCalcs[index];
                      return _FavouriteTile(
                        calculator: calc,
                        onTap: () => _openCalculator(calc.id),
                        onRemove: () => ref
                            .read(favouritesProvider.notifier)
                            .remove(calc.id),
                      );
                    },
                    childCount: favCalcs.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    mainAxisExtent: 84,
                  ),
                ),
              ),

            // Recently Used (latest 5)
            if (recentCalcs.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Text('Recently Used', style: theme.textTheme.titleMedium),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 76,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: recentCalcs.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final calc = recentCalcs[index];
                      return _CompactChipCard(
                        calculator: calc,
                        onTap: () => _openCalculator(calc.id),
                      );
                    },
                  ),
                ),
              ),
            ],

            // Calculator Categories
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Categories',
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(selectedCategoryFilterProvider.notifier)
                            .state = null;
                        ref.read(calculatorSearchQueryProvider.notifier).state =
                            '';
                        context.go('/calculators');
                      },
                      child: Text('All ${CalculatorRegistry.all.length}'),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: CalculatorCategory.values.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final cat = CalculatorCategory.values[index];
                  final count = CalculatorRegistry.byCategory(cat).length;
                  return _CategoryTile(
                    category: cat,
                    count: count,
                    onTap: () {
                      ref
                          .read(selectedCategoryFilterProvider.notifier)
                          .state = cat;
                      ref.read(calculatorSearchQueryProvider.notifier).state =
                          '';
                      context.go('/calculators');
                    },
                  );
                },
              ),
            ),

            // Clinical Support Footer Disclaimer
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                20,
                16,
                108 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(
                  ClinicalConstants.globalDisclaimer,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FavouriteTile extends StatelessWidget {
  const _FavouriteTile({
    required this.calculator,
    required this.onTap,
    required this.onRemove,
  });

  final CalculatorDefinition calculator;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.cardRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.medicalTealSoftDark
                          : AppColors.medicalTealSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      calculator.abbreviation,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.medicalTealDark
                            : AppColors.medicalTeal,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Tooltip(
                    message: 'Remove from favourites',
                    child: InkWell(
                      onTap: onRemove,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.bookmark,
                          size: 16,
                          color: isDark
                              ? AppColors.medicalTealDark
                              : AppColors.primaryNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                calculator.shortName,
                style: theme.textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactChipCard extends StatelessWidget {
  const _CompactChipCard({
    required this.calculator,
    required this.onTap,
  });

  final CalculatorDefinition calculator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 156,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppTheme.cardRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  calculator.abbreviation,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  calculator.shortName,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final CalculatorCategory category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.cardRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceSubtleDark
                      : AppColors.medicalTealSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  category.icon,
                  size: 20,
                  color: isDark
                      ? AppColors.medicalTealDark
                      : AppColors.primaryNavy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.label,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceSubtleDark
                      : AppColors.surfaceSubtleLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.medicalTealDark
                        : AppColors.primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
