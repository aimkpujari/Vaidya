import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../widgets/vaidya_logo.dart';

class LegalInfoScreen extends StatelessWidget {
  const LegalInfoScreen({
    super.key,
    this.initialSection = 'about',
  });

  final String initialSection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = switch (initialSection) {
      'disclaimer' => 'Medical Disclaimer',
      'privacy' => 'Privacy Policy',
      _ => 'About VAIDYA',
    };

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Expanded(child: VaidyaLogo(iconSize: 44)),
                      Text(
                        'v${ClinicalConstants.appVersion}',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 18,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Developed by ${ClinicalConstants.developerName}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/settings/feedback'),
                        child: const Text('Feedback'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'About VAIDYA (${ClinicalConstants.appNameDevanagari})',
            body: ClinicalConstants.aboutText,
            highlighted: initialSection == 'about',
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Medical Disclaimer',
            body: ClinicalConstants.detailedDisclaimer,
            highlighted: initialSection == 'disclaimer',
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Privacy Policy',
            body: ClinicalConstants.privacyPolicy,
            highlighted: initialSection == 'privacy',
          ),
          const SizedBox(height: 16),
          Text(
            'Formula Registry Version: ${ClinicalConstants.registryVersion} · Developer: ${ClinicalConstants.developerName}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.body,
    this.highlighted = false,
  });

  final String title;
  final String body;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: theme.colorScheme.secondary,
                width: 1.4,
              ),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(body, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
