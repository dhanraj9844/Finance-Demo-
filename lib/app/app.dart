import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'theme.dart';
import '../features/settings/providers/theme_provider.dart';

class FinanceApp extends ConsumerWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Watch theme state — rebuilds when theme changes
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'Finance Demo',
      debugShowCheckedModeBanner: false,

      // Light theme
      theme: AppTheme.lightTheme,

      // Dark theme
      darkTheme: AppTheme.darkTheme,

      // Switches between light/dark/system
      themeMode: themeMode,

      routerConfig: router,
    );
  }
}
