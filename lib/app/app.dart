import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/clinical_constants.dart';
import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/calculators/presentation/providers/app_providers.dart';

class VaidyaApp extends ConsumerStatefulWidget {
  const VaidyaApp({super.key});

  @override
  ConsumerState<VaidyaApp> createState() => _VaidyaAppState();
}

class _VaidyaAppState extends ConsumerState<VaidyaApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: ClinicalConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      routerConfig: _router,
    );
  }
}
