import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/masters/presentation/screens/masters_screen.dart';
import '../../features/reports/presentation/screens/assets_screen.dart';
import '../../features/reports/presentation/screens/evaluasi_screen.dart';
import '../../features/reports/presentation/screens/history_screen.dart';
import '../../features/reports/presentation/screens/plan_screen.dart';
import '../../features/reports/presentation/screens/reports_hub_screen.dart';
import '../../features/reports/presentation/screens/wealth_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/transactions/domain/transaction.dart';
import '../../features/transactions/presentation/screens/add_transaction_screen.dart';
import '../../features/transactions/presentation/screens/transactions_screen.dart';
import '../providers/core_providers.dart';
import 'page_transitions.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authLoggedInProvider, (_, _) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  final auth = ref.watch(authLoggedInProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      final loggedIn = auth.asData?.value;
      if (loggedIn == null) return null;
      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => fadePage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/masters',
                builder: (context, state) => const MastersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (context, state) => const ReportsHubScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/transactions/add',
        pageBuilder: (context, state) {
          final existing = state.extra is SpendingTransaction
              ? state.extra as SpendingTransaction
              : null;
          return fadeSlideUpPage(
            key: state.pageKey,
            child: AddTransactionScreen(existing: existing),
          );
        },
      ),
      GoRoute(
        path: '/reports/history',
        pageBuilder: (context, state) => fadeSlideUpPage(
          key: state.pageKey,
          child: const HistoryScreen(),
        ),
      ),
      GoRoute(
        path: '/reports/plan',
        pageBuilder: (context, state) => fadeSlideUpPage(
          key: state.pageKey,
          child: const PlanScreen(),
        ),
      ),
      GoRoute(
        path: '/reports/wealth',
        pageBuilder: (context, state) => fadeSlideUpPage(
          key: state.pageKey,
          child: const WealthScreen(),
        ),
      ),
      GoRoute(
        path: '/reports/assets',
        pageBuilder: (context, state) => fadeSlideUpPage(
          key: state.pageKey,
          child: const AssetsScreen(),
        ),
      ),
      GoRoute(
        path: '/reports/evaluasi',
        pageBuilder: (context, state) => fadeSlideUpPage(
          key: state.pageKey,
          child: const EvaluasiScreen(),
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => fadeSlideUpPage(
          key: state.pageKey,
          child: const SettingsScreen(),
        ),
      ),
    ],
  );
});

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  double _bodyOpacity = 1;

  Future<void> _goBranch(int index) async {
    if (index == widget.navigationShell.currentIndex) {
      widget.navigationShell.goBranch(index);
      return;
    }
    setState(() => _bodyOpacity = 0.72);
    widget.navigationShell.goBranch(index);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    setState(() => _bodyOpacity = 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedOpacity(
        opacity: _bodyOpacity,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: widget.navigationShell,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: _goBranch,
        destinations: const [
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.house),
            selectedIcon: Icon(PhosphorIconsFill.house),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.receipt),
            selectedIcon: Icon(PhosphorIconsFill.receipt),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.squaresFour),
            selectedIcon: Icon(PhosphorIconsFill.squaresFour),
            label: 'Master',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.chartPieSlice),
            selectedIcon: Icon(PhosphorIconsFill.chartPieSlice),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
