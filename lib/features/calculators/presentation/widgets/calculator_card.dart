import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/calculator_definition.dart';

/// Clean, high-contrast medical calculator list tile with bookmark toggle.
class CalculatorCard extends StatelessWidget {
  const CalculatorCard({
    super.key,
    required this.calculator,
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
    this.showCategory = true,
  });

  final CalculatorDefinition calculator;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;
  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final badgeBg =
        isDark ? AppColors.surfaceSubtleDark : AppColors.surfaceSubtleLight;
    final badgeFg =
        isDark ? AppColors.medicalTealDark : AppColors.primaryNavy;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.cardRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 54),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  calculator.abbreviation,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      calculator.name,
                      style: theme.textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      showCategory
                          ? '${calculator.category.label} · ${calculator.formulaReference.formulaName}'
                          : calculator.description,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onToggleFavourite,
                tooltip: isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                icon: Icon(
                  isFavourite ? Icons.bookmark : Icons.bookmark_border,
                  color: isFavourite
                      ? (isDark
                          ? AppColors.medicalTealDark
                          : AppColors.medicalTeal)
                      : theme.colorScheme.onSurfaceVariant,
                  size: 21,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
