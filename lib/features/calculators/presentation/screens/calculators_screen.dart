import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/calculator_category.dart';
import '../../domain/calculator_definition.dart';
import '../../domain/calculator_registry.dart';
import '../providers/app_providers.dart';
import '../widgets/calculator_card.dart';

class CalculatorsScreen extends ConsumerStatefulWidget {
  const CalculatorsScreen({super.key, this.initialCategory});

  final CalculatorCategory? initialCategory;

  @override
  ConsumerState<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends ConsumerState<CalculatorsScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(
      text: ref.read(calculatorSearchQueryProvider),
    );
    if (widget.initialCategory != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedCategoryFilterProvider.notifier).state =
            widget.initialCategory;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final query = ref.watch(calculatorSearchQueryProvider);
    final selectedCat = ref.watch(selectedCategoryFilterProvider);
    final items = ref.watch(filteredCalculatorsProvider);
    final favourites = ref.watch(favouritesProvider);

    if (_searchCtrl.text != query) {
      _searchCtrl.text = query;
      _searchCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: query.length),
      );
    }

    final showGroupedByDepartment =
        selectedCat == null && query.trim().isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinical Calculators'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '${items.length} tools',
                style: TextStyle(
                  fontSize: 12.5,
                  color: isDark
                      ? AppColors.secondaryTextDark
                      : Colors.white.withValues(alpha: 0.88),
                ),
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Search Bar
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _searchCtrl,
                onChanged: (val) =>
                    ref.read(calculatorSearchQueryProvider.notifier).state = val,
                decoration: InputDecoration(
                  hintText: 'Search calculators, formulas...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            ref
                                .read(calculatorSearchQueryProvider.notifier)
                                .state = '';
                          },
                          icon: const Icon(Icons.close, size: 18),
                        )
                      : null,
                ),
              ),
            ),
          ),

          // Clear Non-Scrolling Department / Category Selector
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Departments & Categories',
                          style: theme.textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (selectedCat != null)
                        TextButton(
                          onPressed: () => ref
                              .read(selectedCategoryFilterProvider.notifier)
                              .state = null,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const Text('Show All'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _CategoryFilterPill(
                        label: 'All Departments',
                        count: CalculatorRegistry.all.length,
                        icon: Icons.apps_rounded,
                        selected: selectedCat == null,
                        onTap: () => ref
                            .read(selectedCategoryFilterProvider.notifier)
                            .state = null,
                      ),
                      ...CalculatorCategory.values.map(
                        (cat) => _CategoryFilterPill(
                          label: cat.shortLabel,
                          count: CalculatorRegistry.byCategory(cat).length,
                          icon: cat.icon,
                          selected: selectedCat == cat,
                          onTap: () => ref
                              .read(selectedCategoryFilterProvider.notifier)
                              .state = (selectedCat == cat ? null : cat),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 108),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 40,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No matching calculators',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Clear filters or try another clinical term.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          ref
                              .read(calculatorSearchQueryProvider.notifier)
                              .state = '';
                          ref
                              .read(selectedCategoryFilterProvider.notifier)
                              .state = null;
                        },
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (showGroupedByDepartment)
            ..._buildGroupedSections(context, favourites)
          else ...[
            if (selectedCat != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                sliver: SliverToBoxAdapter(
                  child: _DepartmentHeaderCard(
                    category: selectedCat,
                    count: items.length,
                  ),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                2,
                16,
                104 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final calc = items[index];
                  return CalculatorCard(
                    calculator: calc,
                    isFavourite: favourites.contains(calc.id),
                    onTap: () => context.push('/calculator/${calc.id}'),
                    onToggleFavourite: () => ref
                        .read(favouritesProvider.notifier)
                        .toggle(calc.id),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildGroupedSections(
    BuildContext context,
    List<String> favourites,
  ) {
    final slivers = <Widget>[];
    final categories = CalculatorCategory.values;

    for (var i = 0; i < categories.length; i++) {
      final cat = categories[i];
      final List<CalculatorDefinition> catItems = CalculatorRegistry.byCategory(cat);
      final isLast = i == categories.length - 1;

      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _DepartmentHeaderCard(
              category: cat,
              count: catItems.length,
            ),
          ),
        ),
      );
      slivers.add(
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            isLast ? (108 + MediaQuery.paddingOf(context).bottom) : 12,
          ),
          sliver: SliverList.separated(
            itemCount: catItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, idx) {
              final calc = catItems[idx];
              return CalculatorCard(
                calculator: calc,
                isFavourite: favourites.contains(calc.id),
                onTap: () => context.push('/calculator/${calc.id}'),
                onToggleFavourite: () =>
                    ref.read(favouritesProvider.notifier).toggle(calc.id),
              );
            },
          ),
        ),
      );
    }

    return slivers;
  }
}

class _CategoryFilterPill extends StatelessWidget {
  const _CategoryFilterPill({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = selected
        ? AppColors.primaryNavy
        : (isDark ? AppColors.cardDark : AppColors.cardLight);
    final fg = selected
        ? Colors.white
        : (isDark ? AppColors.primaryTextDark : AppColors.primaryTextLight);
    final borderColor = selected
        ? AppColors.primaryNavy
        : theme.colorScheme.outline;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? Colors.white
                    : (isDark
                        ? AppColors.medicalTealDark
                        : AppColors.primaryNavy),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : (isDark
                          ? AppColors.surfaceSubtleDark
                          : AppColors.surfaceSubtleLight),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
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

class _DepartmentHeaderCard extends StatelessWidget {
  const _DepartmentHeaderCard({
    required this.category,
    required this.count,
  });

  final CalculatorCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceSubtleDark
            : AppColors.medicalTealSoft,
        borderRadius: AppTheme.chipRadius,
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : AppColors.primaryNavy.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              category.icon,
              size: 18,
              color: isDark
                  ? AppColors.medicalTealDark
                  : AppColors.primaryNavy,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isDark
                        ? AppColors.primaryTextDark
                        : AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  category.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(8),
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
        ],
      ),
    );
  }
}
