import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/smtp_feedback_service.dart';
import '../../data/local_storage_repository.dart';
import '../../domain/calculator_category.dart';
import '../../domain/calculator_definition.dart';
import '../../domain/calculator_registry.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden at startup.');
});

final storageRepositoryProvider = Provider<LocalStorageRepository>((ref) {
  return LocalStorageRepository(ref.watch(sharedPreferencesProvider));
});

/// Settings state notifier.
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._repo) : super(_repo.loadSettings());

  final LocalStorageRepository _repo;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _repo.saveSettings(state);
  }

  Future<void> setDefaultUnitSystem(DefaultUnitSystem system) async {
    state = state.copyWith(defaultUnitSystem: system);
    await _repo.saveSettings(state);
  }

  Future<void> setInstantRecalculation(bool enabled) async {
    state = state.copyWith(instantRecalculation: enabled);
    await _repo.saveSettings(state);
  }

  Future<void> setRecordHistory(bool enabled) async {
    state = state.copyWith(recordHistory: enabled);
    await _repo.saveSettings(state);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(storageRepositoryProvider));
});

/// Favourite calculator IDs.
class FavouritesNotifier extends StateNotifier<List<String>> {
  FavouritesNotifier(this._repo) : super(_repo.loadFavourites());

  final LocalStorageRepository _repo;

  Future<void> toggle(String calculatorId) async {
    final next = List<String>.from(state);
    if (next.contains(calculatorId)) {
      next.remove(calculatorId);
    } else {
      next.add(calculatorId);
    }
    state = List.unmodifiable(next);
    await _repo.saveFavourites(state);
  }

  Future<void> remove(String calculatorId) async {
    if (!state.contains(calculatorId)) return;
    state = List.unmodifiable(state.where((id) => id != calculatorId));
    await _repo.saveFavourites(state);
  }

  Future<void> clearAll() async {
    state = const [];
    await _repo.saveFavourites(state);
  }
}

final favouritesProvider =
    StateNotifierProvider<FavouritesNotifier, List<String>>((ref) {
  return FavouritesNotifier(ref.watch(storageRepositoryProvider));
});

/// Latest 5 recently used calculator IDs.
class RecentCalculatorsNotifier extends StateNotifier<List<String>> {
  RecentCalculatorsNotifier(this._repo) : super(_repo.loadRecent());

  final LocalStorageRepository _repo;

  Future<void> recordOpened(String calculatorId) async {
    final next = <String>[
      calculatorId,
      ...state.where((id) => id != calculatorId),
    ].take(LocalStorageRepository.maxRecentCount).toList(growable: false);
    state = List.unmodifiable(next);
    await _repo.saveRecent(state);
  }
}

final recentCalculatorsProvider =
    StateNotifierProvider<RecentCalculatorsNotifier, List<String>>((ref) {
  return RecentCalculatorsNotifier(ref.watch(storageRepositoryProvider));
});

/// Local calculation history (no PII).
class HistoryNotifier extends StateNotifier<List<CalculationHistoryEntry>> {
  HistoryNotifier(this._repo) : super(_repo.loadHistory());

  final LocalStorageRepository _repo;

  Future<void> addEntry(CalculationHistoryEntry entry) async {
    final next = <CalculationHistoryEntry>[
      entry,
      ...state,
    ].take(LocalStorageRepository.maxHistoryCount).toList(growable: false);
    state = List.unmodifiable(next);
    await _repo.saveHistory(state);
  }

  Future<void> removeEntry(String entryId) async {
    state = List.unmodifiable(state.where((e) => e.id != entryId));
    await _repo.saveHistory(state);
  }

  Future<void> clearAll() async {
    state = const [];
    await _repo.clearHistory();
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, List<CalculationHistoryEntry>>((ref) {
  return HistoryNotifier(ref.watch(storageRepositoryProvider));
});

/// Search query & selected category filter for Calculators directory.
final calculatorSearchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryFilterProvider =
    StateProvider<CalculatorCategory?>((ref) => null);

final filteredCalculatorsProvider = Provider<List<CalculatorDefinition>>((ref) {
  final query = ref.watch(calculatorSearchQueryProvider);
  final category = ref.watch(selectedCategoryFilterProvider);
  return CalculatorRegistry.search(query).where((c) {
    if (category != null && c.category != category) return false;
    return true;
  }).toList(growable: false);
});

final smtpFeedbackServiceProvider = Provider<SmtpFeedbackService>((ref) {
  return SmtpFeedbackService();
});
