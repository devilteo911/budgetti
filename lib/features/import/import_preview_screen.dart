import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/import_rules.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/constants/category_icons.dart' show categoryIcon;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/models/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What a test finds on the preview by.
class ImportKeys {
  ImportKeys._();

  static const account = Key('import-account');
  static const confirm = Key('import-confirm');
  static Key row(String id) => ValueKey('import-row-$id');
}

/// One line of a file about to be imported: all the preview needs of it.
class ImportRow {
  const ImportRow({
    required this.id,
    required this.description,
    required this.date,
    required this.amount,
    this.category,
  });

  final String id;
  final String description;
  final DateTime date;
  final double amount;

  /// The name of its category when the file knows one; the icon follows it.
  final String? category;
}

/// The preview of an import (`KitStati.png`, *Importa da Quicken*): how many
/// rows the file holds, what they add up to, the account they go to and the rows
/// themselves. Nothing is written until the amber key: [onConfirm] is the
/// write, and a failure of it is said here, with the screen kept for another
/// try. While it runs the screen cannot be left: its answer would be lost.
///
/// A Quicken file is removable row by row (a swipe) and goes to an account the
/// owner chooses. A [fixedAccount] is for a source that decides its own: a
/// statement lands whole in the review inbox, whose approval picks the wallet,
/// so its tile only says where and its rows stay.
// ponytail: the caller keeps what it needs of the write in a variable its
// [onConfirm] sets; a generic screen answering that value is the way out.
class ImportPreviewScreen extends ConsumerStatefulWidget {
  const ImportPreviewScreen({
    super.key,
    required this.rows,
    required this.onConfirm,
    this.fixedAccount,
    this.now,
  });

  final List<ImportRow> rows;
  final String? fixedAccount;

  /// Pins "today" for a test (the days under the names); the clock when null.
  final DateTime? now;

  /// Writes the rows that are left, into the chosen account (null with a
  /// [fixedAccount]). The screen closes, answering `true`, when it returns.
  final Future<void> Function(List<ImportRow> kept, String? accountId)
  onConfirm;

  @override
  ConsumerState<ImportPreviewScreen> createState() =>
      _ImportPreviewScreenState();
}

/// The confirm key and its margins stand 80 high: a toast keeps clear of them,
/// so the retry after a failed write is the next touch.
const double _footClearance = 96;

class _ImportPreviewScreenState extends ConsumerState<ImportPreviewScreen> {
  late final List<ImportRow> _rows = [...widget.rows];
  String? _chosen;
  bool _busy = false;

  bool get _removable => widget.fixedAccount == null;

  /// The chosen account, else the default one, else the first: read, never
  /// stored.
  Account? _accountOf(List<Account> accounts) {
    if (accounts.isEmpty) return null;
    return accounts.firstWhere(
      (a) => a.id == _chosen,
      orElse: () =>
          accounts.firstWhere((a) => a.isDefault, orElse: () => accounts.first),
    );
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      instrumentToast(context, message, clearance: _footClearance),
    );

  Future<void> _pickAccount(List<Account> accounts) async {
    final picked = await showChoiceSheet(
      context,
      title: context.l10n.importSelectWalletTitle,
      selectedId: _accountOf(accounts)?.id,
      options: [
        for (final a in accounts) ChoiceOption(id: a.id, title: a.name),
      ],
    );
    if (picked?.id != null && mounted) setState(() => _chosen = picked!.id);
  }

  Future<void> _confirm(Account? account) async {
    final l10n = context.l10n;
    if (_removable && account == null) {
      _toast(l10n.importSelectWalletError);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onConfirm(List.of(_rows), _removable ? account?.id : null);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e, st) {
      if (mounted) _toast(l10n.importError(errorText(context, e, st)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final currency = ref.watch(currencyProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final account = _accountOf(accounts);
    final reading = previewReading(_rows.map((r) => r.amount));
    final total = _signedMoney(currency, reading.total);
    final now = widget.now ?? DateTime.now();
    final locale = Localizations.localeOf(context).toString();

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              InstrumentHeader(
                title: l10n.importPreviewTitle,
                close: true,
                // a write on its way has no way out: its answer would be lost
                onBack: _busy ? () {} : null,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: InstrumentDisplay(
                  label: l10n.importFoundLabel,
                  figure: '${reading.count}',
                  figureStyle: StrumentoText.figureBoard,
                  tightFigure: true,
                  caption: _removable
                      ? l10n.importCaptionQif(total)
                      : l10n.importCaptionStatement(total),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: InstrumentTile(
                  key: ImportKeys.account,
                  label: l10n.importToWallet,
                  value:
                      widget.fixedAccount ??
                      account?.name ??
                      l10n.importSelectWalletTitle,
                  height: 66,
                  placeholder: account == null && _removable,
                  onPressed: _removable && accounts.isNotEmpty
                      ? () => _pickAccount(accounts)
                      : null,
                  inert: !_removable,
                  trailing: _removable
                      ? Icon(Icons.chevron_right, size: 22, color: t.soft)
                      : null,
                ),
              ),
              Expanded(
                // clipped: the first row's own square face would cover the
                // sheet's rounded corners
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                  child: ColoredBox(
                    color: t.sheet,
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            itemCount: _rows.length,
                            itemBuilder: (context, i) {
                              final row = _rows[i];
                              return _PreviewRow(
                                key: ImportKeys.row(row.id),
                                row: row,
                                now: now,
                                locale: locale,
                                removable: _removable,
                                // by id: the index is the one of this build
                                onRemoved: () => setState(
                                  () =>
                                      _rows.removeWhere((r) => r.id == row.id),
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            14,
                            8,
                            14,
                            MediaQuery.viewPaddingOf(context).bottom + 16,
                          ),
                          child: BarButton(
                            key: ImportKeys.confirm,
                            label: l10n.importConfirm,
                            wide: true,
                            busy: _busy,
                            onPressed: _busy || _rows.isEmpty
                                ? null
                                : () => _confirm(account),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "−1.482,60 €": the minus sign, not the hyphen.
String _signedMoney(NumberFormat currency, double v) =>
    v < 0 ? '−${currency.format(-v)}' : currency.format(v);

// The preview's rows are the board's compact ones, not the Movimenti list's
// 61 high: a 52 line, a 36 disc and 24 on either side.
const double _rowHeight = 52;
const double _rowInset = 24;

/// A row of the preview: the icon of its category on the ink's tint, its name,
/// its day and what it came to; a swipe takes it off when [removable].
class _PreviewRow extends ConsumerWidget {
  const _PreviewRow({
    super.key,
    required this.row,
    required this.now,
    required this.locale,
    required this.removable,
    required this.onRemoved,
  });

  final ImportRow row;
  final DateTime now;
  final String locale;
  final bool removable;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final currency = ref.watch(currencyProvider);
    final icons = ref.watch(categoryIconCacheProvider);
    final icon =
        icons[row.category] ??
        categoryIcon(row.category ?? '', isIncome: row.amount > 0);
    final plain = plainMoney(currency, row.amount.abs());
    final amount = row.amount > 0
        ? '+$plain'
        : row.amount < 0
        ? '−$plain'
        : plain;
    final name = importTitle(row.description);
    final text = StrumentoText.value.copyWith(
      color: t.ink,
      fontSize: 14.5,
      height: 1.15,
    );

    final content = DecoratedBox(
      decoration: BoxDecoration(color: t.sheet),
      child: Container(
        height: _rowHeight,
        margin: const EdgeInsets.symmetric(horizontal: _rowInset),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: t.soft.withValues(alpha: 0.15)),
          ),
        ),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.ink.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 36,
                child: Icon(icon, size: 17, color: t.ink),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? '—' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    importDay(row.date, now, locale),
                    style: StrumentoText.label.copyWith(
                      color: t.soft,
                      fontSize: 12,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(amount, style: text),
          ],
        ),
      ),
    );
    if (!removable) return content;

    Widget background(Alignment side) => ColoredBox(
      color: t.tile,
      child: Align(
        alignment: side,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _rowInset),
          child: Icon(Icons.delete_outline, color: t.ink),
        ),
      ),
    );

    return Dismissible(
      key: ValueKey('dismiss-${row.id}'),
      background: background(Alignment.centerLeft),
      secondaryBackground: background(Alignment.centerRight),
      onDismissed: (_) => onRemoved(),
      child: Semantics(
        // the swipe has no visible control: a screen reader gets it as an action
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.commonDelete): onRemoved,
        },
        child: content,
      ),
    );
  }
}
