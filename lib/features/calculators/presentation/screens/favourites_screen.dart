import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/calculator_definition.dart';
import '../../domain/calculator_registry.dart';
import '../providers/app_providers.dart';
import '../widgets/calculator_card.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favIds = ref.watch(favouritesProvider);
    final favCalcs = favIds
        .map(CalculatorRegistry.findById)
        .whereType<CalculatorDefinition>()
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: [
          if (favCalcs.isNotEmpty)
            TextButton(
              onPressed: () => context.go('/calculators'),
              child: const Text(
                'Browse All',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: favCalcs.isEmpty
          ? Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  104 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmark_border,
                      size: 44,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No Favourite Calculators Yet',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Bookmark your frequently used clinical tools from the Calculators list or any calculator screen for fast consultation access.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/calculators'),
                      icon: const Icon(Icons.calculate_outlined, size: 18),
                      label: const Text('Browse Calculators'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                104 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: favCalcs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final calc = favCalcs[index];
                return CalculatorCard(
                  calculator: calc,
                  isFavourite: true,
                  onTap: () => context.push('/calculator/${calc.id}'),
                  onToggleFavourite: () =>
                      ref.read(favouritesProvider.notifier).remove(calc.id),
                );
              },
            ),
    );
  }
}
