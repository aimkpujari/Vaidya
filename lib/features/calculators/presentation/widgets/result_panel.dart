import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/calculation_result.dart';

/// Displays validated clinical calculation output, formula, breakdown,
/// interpretation, warnings, and equation limitations.
class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.result,
    required this.onCopy,
    required this.onShare,
  });

  final CalculationResult result;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final badgeStyle = _severityColors(result.classificationSeverity, isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Main Result Highlight Card
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: AppTheme.cardRadius,
            side: BorderSide(
              color: isDark
                  ? AppColors.medicalTealDark.withValues(alpha: 0.6)
                  : AppColors.primaryNavy.withValues(alpha: 0.25),
              width: 1.3,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        result.primaryLabel.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onCopy,
                      tooltip: 'Copy result',
                      icon: const Icon(Icons.copy_outlined, size: 19),
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      onPressed: onShare,
                      tooltip: 'Share result',
                      icon: const Icon(Icons.share_outlined, size: 19),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        result.formattedPrimary ?? '—',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: isDark
                              ? AppColors.primaryTextDark
                              : AppColors.primaryNavy,
                        ),
                      ),
                    ),
                    if (result.primaryUnit != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        result.primaryUnit!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.medicalTealDark
                              : AppColors.medicalTeal,
                        ),
                      ),
                    ],
                  ],
                ),
                if (result.classification != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: badgeStyle.bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: badgeStyle.fg.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      result.classification!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: badgeStyle.fg,
                      ),
                    ),
                  ),
                ],
                if (result.secondaryValues.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: result.secondaryValues
                        .map((sec) => _SecondaryTile(sec: sec))
                        .toList(growable: false),
                  ),
                ],
                if (result.formulaUsed != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceSubtleDark
                          : AppColors.surfaceSubtleLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Formula: ${result.formulaUsed}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Unusual / physiological boundary flags
        if (result.unusualFlags.isNotEmpty) ...[
          const SizedBox(height: 12),
          _NoticeCard(
            title: 'Input Plausibility Notice',
            messages: result.unusualFlags,
            icon: Icons.warning_amber_rounded,
            fg: AppColors.warning,
            bg: isDark ? AppColors.warningBgDark : AppColors.warningBgLight,
          ),
        ],

        // Clinical Warnings
        if (result.warnings.isNotEmpty) ...[
          const SizedBox(height: 12),
          _NoticeCard(
            title: 'Clinical Safety Notice',
            messages: result.warnings,
            icon: Icons.health_and_safety_outlined,
            fg: AppColors.warning,
            bg: isDark ? AppColors.warningBgDark : AppColors.warningBgLight,
          ),
        ],

        // Calculation Breakdown
        if (result.breakdownSteps.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step-by-Step Calculation',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  ...result.breakdownSteps.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 20,
                                child: Text(
                                  '${entry.key + 1}.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ],

        // Interpretation & Limitations
        if (result.interpretation != null || result.limitations.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (result.interpretation != null) ...[
                    Text(
                      'Clinical Interpretation',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      result.interpretation!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  if (result.interpretation != null &&
                      result.limitations.isNotEmpty)
                    const SizedBox(height: 12),
                  if (result.limitations.isNotEmpty) ...[
                    Text(
                      'Equation Limitations',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    ...result.limitations.map(
                      (lim) => Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• '),
                            Expanded(
                              child: Text(lim, style: theme.textTheme.bodySmall),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  static ({Color fg, Color bg}) _severityColors(
    ResultSeverity severity,
    bool isDark,
  ) {
    switch (severity) {
      case ResultSeverity.normal:
        return (
          fg: isDark ? const Color(0xFF4ADE80) : AppColors.success,
          bg: isDark ? AppColors.successBgDark : AppColors.successBgLight,
        );
      case ResultSeverity.caution:
        return (
          fg: isDark ? const Color(0xFFFBBF24) : AppColors.warning,
          bg: isDark ? AppColors.warningBgDark : AppColors.warningBgLight,
        );
      case ResultSeverity.elevatedRisk:
        return (
          fg: isDark ? const Color(0xFFF87171) : AppColors.danger,
          bg: isDark ? AppColors.dangerBgDark : AppColors.dangerBgLight,
        );
      case ResultSeverity.info:
        return (
          fg: isDark ? AppColors.medicalTealDark : AppColors.primaryNavy,
          bg: isDark ? AppColors.infoBgDark : AppColors.infoBgLight,
        );
      case ResultSeverity.neutral:
        return (
          fg: isDark ? AppColors.primaryTextDark : AppColors.secondaryNavy,
          bg: isDark ? AppColors.surfaceSubtleDark : AppColors.surfaceSubtleLight,
        );
    }
  }
}

class _SecondaryTile extends StatelessWidget {
  const _SecondaryTile({required this.sec});

  final SecondaryResultValue sec;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceSubtleDark
            : AppColors.surfaceSubtleLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(sec.label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                sec.value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text(sec.unit, style: theme.textTheme.bodySmall),
            ],
          ),
          if (sec.note != null) ...[
            const SizedBox(height: 2),
            Text(
              sec.note!,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.title,
    required this.messages,
    required this.icon,
    required this.fg,
    required this.bg,
  });

  final String title;
  final List<String> messages;
  final IconData icon;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppTheme.cardRadius,
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...messages.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                m,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      height: 1.4,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
