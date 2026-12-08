import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/core_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_scroll_behavior.dart';
import 'core/widgets/ui_kit.dart';

class BobolApp extends ConsumerWidget {
  const BobolApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dioAsync = ref.watch(dioProvider);
    final themeMode = ref.watch(themeModeProvider);

    Widget bootApp({required Widget home}) {
      return MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        scrollBehavior: const AppScrollBehavior(),
        home: home,
      );
    }

    return dioAsync.when(
      loading: () => bootApp(
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (e, _) => bootApp(
        home: Scaffold(
          body: AppScaffoldBackground(
            child: Center(
              child: AppErrorState(
                error: e,
                title: 'Gagal menyiapkan jaringan',
              ),
            ),
          ),
        ),
      ),
      data: (_) {
        final auth = ref.watch(authLoggedInProvider);
        return auth.when(
          loading: () => bootApp(
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (e, _) => bootApp(
            home: Scaffold(
              body: AppScaffoldBackground(
                child: Center(
                  child: AppErrorState(
                    error: e,
                    title: 'Gagal cek sesi',
                    onRetry: () => ref.invalidate(authLoggedInProvider),
                  ),
                ),
              ),
            ),
          ),
          data: (_) {
            final router = ref.watch(appRouterProvider);
            return MaterialApp.router(
              title: 'Bobol',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              scrollBehavior: const AppScrollBehavior(),
              routerConfig: router,
            );
          },
        );
      },
    );
  }
}
