import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/features/dashboard/widgets/dashboard_skeletons.dart';
import 'package:budgetti/features/dashboard/widgets/home_body.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/skeleton.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart'
    show DockMetrics;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _checkPermissions();
    // Sync with Google Sheets on app start
    Future.microtask(() => ref.read(financeServiceProvider).syncSheets());
  }

  Future<void> _checkPermissions() async {
    final persistence = ref.read(persistenceServiceProvider);
    final notificationService = ref.read(notificationServiceProvider);

    if (persistence.getNotificationsEnabled()) {
      final granted = await notificationService.isPermissionGranted();
      if (!granted) {
        await notificationService.requestPermissions();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final userProfileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      body: SafeArea(
        child: userProfileAsync.when(
          loading: () => const ShimmerLoading(child: DashboardSkeleton()),
          error: (err, stack) => ErrorState(
            error: err,
            footClearance: DockMetrics.clearance(context),
            onRetry: () => ref.invalidate(userProfileProvider),
          ),
          data: (profile) {
            // Check if profile exists, if not redirect to onboarding
            if (profile == null) {
              // Schedule redirect after build
              WidgetsBinding.instance.addPostFrameCallback((_) {
                 context.go('/onboarding');
              });
              return const Center(child: CircularProgressIndicator());
            }

            return accountsAsync.when(
              loading: () => const ShimmerLoading(child: DashboardSkeleton()),
              error: (err, stack) => ErrorState(
                error: err,
                footClearance: DockMetrics.clearance(context),
                onRetry: () => ref.invalidate(accountsProvider),
              ),
              data: (accounts) {
                if (accounts.isEmpty) {
                  // the empty Home: the word, and the way to the first account
                  final t = StrumentoTokens.of(context);
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.dashNoAccounts,
                            style: StrumentoText.value.copyWith(color: t.ink),
                          ),
                          const SizedBox(height: 24),
                          BarButton(
                            label: context.l10n.setNewWallet,
                            onPressed: () => context.push('/settings/wallets'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final dashboardStatsAsync = ref.watch(dashboardStatsProvider);

                return dashboardStatsAsync.when(
                  loading: () =>
                      const ShimmerLoading(child: DashboardSkeleton()),
                  error: (err, stack) => ErrorState(
                    error: err,
                    footClearance: DockMetrics.clearance(context),
                    // the stats are derived from these two reads: invalidating
                    // the derived provider would re-read the same fault
                    onRetry: () => ref
                      ..invalidate(accountsProvider)
                      ..invalidate(transactionsProvider),
                  ),
                  data: (stats) => const HomeBody(),
                );
              },
            );
          },
        ),
      ),
    );
  }

}
