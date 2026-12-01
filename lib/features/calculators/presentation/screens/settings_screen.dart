import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../../data/local_storage_repository.dart';
import '../../domain/calculator_registry.dart';
import '../providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearHistory(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Calculation History?'),
        content: const Text(
          'All locally saved calculation history will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(historyProvider.notifier).clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Calculation history cleared')),
        );
      }
    }
  }

  Future<void> _confirmClearFavourites(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Favourites?'),
        content: const Text('Remove all bookmarked calculators?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(favouritesProvider.notifier).clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Favourites cleared')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final favouritesCount = ref.watch(favouritesProvider).length;
    final historyCount = ref.watch(historyProvider).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (sel) => ref
                          .read(settingsProvider.notifier)
                          .setThemeMode(sel.first),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          Text('Clinical Preferences', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Default Lab Units', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Preferred starting unit where multiple laboratory units are supported (e.g., creatinine, glucose, WBC).',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<DefaultUnitSystem>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: DefaultUnitSystem.conventional,
                              label: Text('Conventional'),
                            ),
                            ButtonSegment(
                              value: DefaultUnitSystem.si,
                              label: Text('SI Units'),
                            ),
                          ],
                          selected: {settings.defaultUnitSystem},
                          onSelectionChanged: (sel) => ref
                              .read(settingsProvider.notifier)
                              .setDefaultUnitSystem(sel.first),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Instant Recalculation'),
                  subtitle: const Text(
                    'Update results automatically once all required inputs are filled.',
                  ),
                  value: settings.instantRecalculation,
                  onChanged: (val) => ref
                      .read(settingsProvider.notifier)
                      .setInstantRecalculation(val),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Save Anonymous Calculation History'),
                  subtitle: const Text(
                    'Store calculated results locally without patient identifiers.',
                  ),
                  value: settings.recordHistory,
                  onChanged: (val) => ref
                      .read(settingsProvider.notifier)
                      .setRecordHistory(val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Text('Data Management', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bookmark_border),
                  title: const Text('Manage Favourites'),
                  subtitle: Text('$favouritesCount bookmarked calculators'),
                  trailing: favouritesCount > 0
                      ? TextButton(
                          onPressed: () =>
                              _confirmClearFavourites(context, ref),
                          child: const Text('Clear'),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: () => context.go('/favourites'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Clear Calculation History'),
                  subtitle: Text('$historyCount saved local entries'),
                  onTap: historyCount > 0
                      ? () => _confirmClearHistory(context, ref)
                      : null,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Text('Feedback & Formula Requests', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.feedback_outlined),
              title: const Text('Send Feedback / Request Formula'),
              subtitle: const Text(
                'Send feedback, formula requests & advice directly to the developer',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/feedback'),
            ),
          ),

          const SizedBox(height: 18),
          Text('Clinical Governance & About', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Formula References'),
                  subtitle: Text(
                    'Versioned clinical equations, citations & limitations (${CalculatorRegistry.all.length})',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/references'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.health_and_safety_outlined),
                  title: const Text('Medical Disclaimer'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/about?section=disclaimer'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/about?section=privacy'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About VAIDYA'),
                  subtitle: const Text(
                    'Version ${ClinicalConstants.appVersion} (Build ${ClinicalConstants.buildNumber}) · Developed by ${ClinicalConstants.developerName}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/about?section=about'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Developed by ${ClinicalConstants.developerName}',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 100 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}
