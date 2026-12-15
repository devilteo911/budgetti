import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/settings_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/features/budget/widgets/budget_disc.dart';
import 'package:budgetti/features/settings/wallet_editor_screen.dart';
import 'package:budgetti/features/settings/widgets/manage_page.dart';
import 'package:budgetti/models/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What a test finds in the list of accounts by.
class WalletKeys {
  WalletKeys._();

  /// The + of the head, and the button of the empty list.
  static const add = Key('wallets-add');
  static const addEmpty = Key('wallets-add-empty');
  static Key row(String id) => ValueKey('wallet-row-$id');
  static Key star(String id) => ValueKey('wallet-star-$id');
}

/// *Conti*: what the accounts add up to on the display, a row each with its
/// balance and since when it counts, the star that marks the default. A touch on
/// the row edits it; deleting lives inside the editor (the board's words).
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  void _edit(BuildContext context, [Account? wallet]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WalletEditorScreen(wallet: wallet),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyProvider);
    final async = ref.watch(accountsProvider);
    final accounts = async.value;
    final total = accounts?.fold<double>(0, (sum, a) => sum + a.balance);

    return ManagePage(
      title: l10n.setWallets,
      addLabel: l10n.setNewWallet,
      addKey: WalletKeys.add,
      onAdd: () => _edit(context),
      display: InstrumentDisplay(
        // dashes while the accounts load, not a false zero
        label: accounts == null
            ? l10n.setWallets
            : l10n.homeBalanceOn(accounts.length),
        figure: total == null ? null : plainMoney(currency, total),
        unit: currency.currencySymbol,
        figureStyle: StrumentoText.figureBoard,
        smallCents: true,
      ),
      child: accounts == null
          ? async.hasError
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: ErrorState(
                      error: async.error!,
                      compact: true,
                      onRetry: () => ref.invalidate(accountsProvider),
                    ),
                  )
                : const SheetSkeleton()
          : accounts.isEmpty
          ? ManageEmpty(
              text: l10n.setNoWallets,
              action: BarButton(
                key: WalletKeys.addEmpty,
                label: l10n.setNewWallet,
                onPressed: () => _edit(context),
              ),
            )
          : RefreshIndicator(
              // accounts are stream-backed, so a local edit lands by itself:
              // pulling from the server is what a refresh means here
              onRefresh: () => performPocketBaseSync(ref),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  22,
                  6,
                  22,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  for (var i = 0; i < accounts.length; i++)
                    _AccountRow(
                      account: accounts[i],
                      currency: currency,
                      hairline: i < accounts.length - 1,
                      onEdit: () => _edit(context, accounts[i]),
                      onStar: () => ref
                          .read(financeServiceProvider)
                          .updateAccount(accounts[i].copyWith(isDefault: true)),
                    ),
                ],
              ),
            ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.account,
    required this.currency,
    required this.hairline,
    required this.onEdit,
    required this.onStar,
  });

  final Account account;
  final NumberFormat currency;
  final bool hairline;
  final VoidCallback onEdit;
  final VoidCallback onStar;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final since = account.initialBalanceDate;
    final day = since == null ? null : DateFormat.yMMMd(locale).format(since);
    final line = account.isDefault
        ? (day == null
              ? l10n.setWalletDefaultAll
              : l10n.setWalletDefaultSince(day))
        : (day == null ? l10n.setAllTransactions : l10n.setWalletSince(day));

    return Column(
      key: WalletKeys.row(account.id),
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: InstrumentRow(
                title: account.name,
                subtitle: line,
                leading: BudgetDisc(icon: _icon(account.name)),
                vertical: 13,
                hairline: false,
                onTap: onEdit,
                trailing: Text(
                  plainMoney(currency, account.balance),
                  style: StrumentoText.detail.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            // its own node beside the row: a screen reader reaches both
            _Star(
              key: WalletKeys.star(account.id),
              isDefault: account.isDefault,
              label: account.isDefault
                  ? l10n.setWalletDefault
                  : l10n.setSetAsDefault,
              onPressed: account.isDefault ? null : onStar,
            ),
          ],
        ),
        if (hairline)
          ColoredBox(
            color: t.ink.withValues(alpha: 0.1),
            child: const SizedBox(height: 1, width: double.infinity),
          ),
      ],
    );
  }

  static IconData _icon(String name) => switch (accountKind(name)) {
    AccountKind.bank => Icons.account_balance_outlined,
    AccountKind.card => Icons.credit_card_outlined,
    AccountKind.web => Icons.language,
    AccountKind.cash => Icons.payments_outlined,
  };
}

/// The star of a row: a dark disc with an amber star on the default account, an
/// outlined one on the others, where a touch makes it the default.
class _Star extends StatelessWidget {
  const _Star({
    super.key,
    required this.isDefault,
    required this.label,
    required this.onPressed,
  });

  final bool isDefault;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: onPressed != null,
      selected: isDefault,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.9,
        builder: (context, pressed) => SizedBox.square(
          dimension: 48,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDefault
                    ? t.inverseFace
                    : t.ink.withValues(alpha: 0.07),
              ),
              child: SizedBox.square(
                dimension: 34,
                child: Icon(
                  isDefault ? Icons.star : Icons.star_border,
                  size: 18,
                  color: isDefault ? t.amber : t.soft,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
