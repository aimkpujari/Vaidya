import 'package:flutter/material.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Compact VAIDYA emblem + bilingual wordmark using the transparent VAIDYA logo.
class VaidyaLogo extends StatelessWidget {
  const VaidyaLogo({
    super.key,
    this.iconSize = 42,
    this.onDarkHeader = false,
  });

  final double iconSize;
  final bool onDarkHeader;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = onDarkHeader
        ? Colors.white
        : (isDark ? AppColors.primaryTextDark : AppColors.primaryNavy);
    final devanagariColor = onDarkHeader
        ? Colors.white.withValues(alpha: 0.85)
        : (isDark ? AppColors.medicalTealDark : AppColors.medicalTeal);

    final logoImage = Image.asset(
      'assets/images/vaidya_mark.png',
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Container(
        width: iconSize,
        height: iconSize,
        decoration: BoxDecoration(
          color: AppColors.primaryNavy,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.medical_services_outlined,
          color: Colors.white,
          size: 20,
        ),
      ),
    );

    // Keep transparent logo crisp and high-contrast when rendered over dark headers or dark cards
    final emblem = (onDarkHeader || isDark)
        ? Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: logoImage,
          )
        : logoImage;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        emblem,
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 2,
                children: [
                  Text(
                    ClinicalConstants.appName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    ClinicalConstants.appNameDevanagari,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: devanagariColor,
                    ),
                  ),
                ],
              ),
              Text(
                ClinicalConstants.tagline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: onDarkHeader
                      ? Colors.white.withValues(alpha: 0.78)
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
