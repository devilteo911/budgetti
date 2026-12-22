import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/launch_coin.dart';
import 'package:budgetti/features/transactions/add_transaction_screen.dart';
import 'package:budgetti/core/services/motion_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The branch of Movimenti in the shell.
const kMovimentiBranch = 1;

/// Whether the bottom bar is on screen. It steps aside for the keyboard, and
/// for Movimenti's own bar while rows are selected there: a selection left over
/// must not hide the bar on another tab, where it would be the only way out.
bool bottomBarShown({
  required bool keyboardOpen,
  required int branch,
  required bool selecting,
}) => !keyboardOpen && !(selecting && branch == kMovimentiBranch);

class ScaffoldWithNavBar extends ConsumerStatefulWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends ConsumerState<ScaffoldWithNavBar>
    with WidgetsBindingObserver {
  late MotionService _motionService;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _motionService = MotionService(onTwistDetected: _onTwistDetected);
    // Defer sensor subscription to after first frame to avoid blocking initial render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _motionService.startListening();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _motionService.stopListening();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _motionService.stopListening();
    } else if (state == AppLifecycleState.resumed) {
      _motionService.startListening();
    }
  }

  void _onTwistDetected() {
    // Only trigger if a modal is not already showing (optional but safer)
    if (!mounted) return;

    HapticFeedback.heavyImpact();

    _onAddTransaction(triggerScan: true);
  }

  void _onAddTransaction({bool triggerScan = false}) {
    openAddTransaction(context, triggerScan: triggerScan);
  }

  void _goBranch(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    // The body resizes for the keyboard, which would carry the bar up with it
    // and park it over whatever the user is typing against (the ledger search).
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final selecting = ref.watch(
      transactionSelectionProvider.select((s) => s.isNotEmpty),
    );
    final holdsBack =
        currentIndex == kMovimentiBranch &&
        ref.watch(movimentiHoldsBackProvider);

    // The screen's own PopScope ends the selection or the search, but it sits
    // in the tab's navigator. Closing a sheet over it makes the app's root
    // navigator report "nothing to pop", and the last report wins: Back then
    // left the app. A PopScope on this route, the root's, keeps the report true
    // for as long as Movimenti holds Back. It never fires: the tab's goes first.
    return PopScope(
      canPop: !holdsBack,
      child: DockSnackBarTheme(
        child: Scaffold(
          extendBody: true,
          body: Stack(
            children: [
              // The body runs to the bottom edge, under the bar. Screens that want
              // their last scroll item fully visible above it end their scrollable
              // with DockMetrics.clearance.
              Positioned.fill(child: widget.navigationShell),
              if (bottomBarShown(
                keyboardOpen: keyboardOpen,
                branch: currentIndex,
                selecting: selecting,
              ))
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: BottomBar(
                    slots: buildNavSlots(
                      context.l10n,
                      reviewCount: ref.watch(reviewInboxCountProvider),
                      onAdd: () {
                        HapticFeedback.mediumImpact();
                        _onAddTransaction();
                      },
                    ),
                    currentBranchIndex: currentIndex,
                    onBranchSelected: _goBranch,
                  ),
                ),
              // Live backend-sync indicator, top-right, above all screens.
              Positioned(
                top: MediaQuery.of(context).viewPadding.top + 12,
                right: 16,
                child: ValueListenableBuilder<bool>(
                  valueListenable: ref
                      .watch(pocketBaseSyncServiceProvider)
                      .syncing,
                  builder: (context, syncing, _) =>
                      syncing ? const _SyncSpinner() : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A spinning sync arrow shown while data is being pushed/pulled from the
/// backend. Mounted only during a sync, so the animation stops when idle.
class _SyncSpinner extends StatefulWidget {
  const _SyncSpinner();

  @override
  State<_SyncSpinner> createState() => _SyncSpinnerState();
}

class _SyncSpinnerState extends State<_SyncSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer.withValues(alpha: 0.7),
        shape: BoxShape.circle,
      ),
      child: RotationTransition(
        turns: _controller,
        child: Icon(Icons.sync, size: 18, color: scheme.primary),
      ),
    );
  }
}

@visibleForTesting
class NavSlot {
  final int? branchIndex;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final VoidCallback? onAction;

  /// Items waiting behind this slot; a badge shows when above zero.
  final int badge;

  /// What a screen reader adds to [label] when [badge] is showing.
  final String? badgeLabel;

  const NavSlot._({
    this.branchIndex,
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.onAction,
    this.badge = 0,
    this.badgeLabel,
  });

  factory NavSlot.branch(
    int index,
    IconData icon,
    IconData activeIcon,
    String label, {
    int badge = 0,
    String? badgeLabel,
  }) => NavSlot._(
    branchIndex: index,
    icon: icon,
    activeIcon: activeIcon,
    label: label,
    badge: badge,
    badgeLabel: badgeLabel,
  );

  factory NavSlot.action(IconData icon, String label, VoidCallback onTap) =>
      NavSlot._(icon: icon, activeIcon: icon, label: label, onAction: onTap);

  bool get isAction => onAction != null;
}

/// Where the bar sits, for every screen that scrolls underneath it.
abstract final class DockMetrics {
  /// The bar's height above the gesture-bar inset. Must equal [BottomBar]'s
  /// rendered height without an inset (asserted in test/dock_clearance_test.dart).
  static const double height = 64;

  /// How much of a screen's bottom the bar covers, plus a little air. Every
  /// scrollable in the shell ends with this much padding, so its last row can be
  /// scrolled clear of the bar instead of ending underneath it.
  static double clearance(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom + height + 16;
}

/// Makes the snackbars of the scaffold below float above the bar instead of
/// across it. Screens inside the shell have nested scaffolds, and the messenger
/// shows a snackbar in the outermost one — ScaffoldWithNavBar's — which has no
/// bottom bar of its own to lift it, so the lift is the theme's inset.
class DockSnackBarTheme extends StatelessWidget {
  const DockSnackBarTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        snackBarTheme: theme.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          // The scaffold already keeps a floating snackbar out of the gesture
          // inset, so only the bar itself is left to clear: its height, and 8 dp
          // of air above it.
          insetPadding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            DockMetrics.height + 8,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// The bar at the bottom of the four main screens: a strip across the screen on
/// the sheet colour, with a hairline above it. The screen you are on is the
/// filled icon in ink, the others thin and soft; the add key is the round amber
/// one. A lamp on a place means something waits there.
@visibleForTesting
class BottomBar extends StatelessWidget {
  final List<NavSlot> slots;
  final int currentBranchIndex;
  final ValueChanged<int> onBranchSelected;

  const BottomBar({
    super.key,
    required this.slots,
    required this.currentBranchIndex,
    required this.onBranchSelected,
  });

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sheet,
        border: Border(top: BorderSide(color: t.soft.withValues(alpha: 0.2))),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: SizedBox(
          height: DockMetrics.height,
          child: Row(
            children: [
              for (final s in slots)
                Expanded(
                  child: s.isAction
                      ? Center(
                          child: ValueListenableBuilder(
                            valueListenable: LaunchCoin.keyRise,
                            builder: (context, rise, child) =>
                                Transform.translate(
                                  offset: Offset(0, 90 * (1 - rise)),
                                  child: child,
                                ),
                            child: RoundKey(
                              icon: s.icon,
                              label: s.label,
                              tone: RoundKeyTone.amber,
                              size: 52,
                              onPressed: s.onAction,
                            ),
                          ),
                        )
                      : _Place(
                          slot: s,
                          selected: s.branchIndex == currentBranchIndex,
                          onTap: () => onBranchSelected(s.branchIndex!),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final NavSlot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    // The bar has no words, so what a screen reader says comes from here, with
    // the count a lamp would only hint at.
    return Semantics(
      label: slot.badge > 0 && slot.badgeLabel != null
          ? '${slot.label}, ${slot.badgeLabel}'
          : slot.label,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                selected ? slot.activeIcon : slot.icon,
                size: 26,
                color: selected ? t.ink : t.soft,
              ),
              if (slot.badge > 0)
                const Positioned(top: -2, right: -4, child: Lamp(on: true)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nav slots: 4 branches + the centre action. Branch indices map 1:1 to
/// StatefulShellRoute branches in app_router.dart. [reviewCount] — bank drafts
/// plus unreadable messages waiting in the review inbox — rides on History,
/// where the inbox banner lives.
@visibleForTesting
List<NavSlot> buildNavSlots(
  AppLocalizations l10n, {
  required int reviewCount,
  required VoidCallback onAdd,
}) => [
  NavSlot.branch(0, Icons.home_outlined, Icons.home, l10n.authNavDashboard),
  NavSlot.branch(
    kMovimentiBranch,
    Icons.sort,
    Icons.sort,
    l10n.authNavHistory,
    badge: reviewCount,
    badgeLabel: l10n.txReviewBannerCount(reviewCount),
  ),
  NavSlot.action(Icons.add, l10n.commonAdd, onAdd),
  NavSlot.branch(2, Icons.bar_chart, Icons.bar_chart, l10n.authNavStats),
  NavSlot.branch(
    3,
    Icons.wb_sunny_outlined,
    Icons.wb_sunny_outlined,
    l10n.authNavSettings,
  ),
];
