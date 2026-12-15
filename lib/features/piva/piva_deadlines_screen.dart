import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/features/piva/piva_calendar.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The keys of the screen, for the tests that follow a tap.
class PivaDeadlinesScreenKeys {
  PivaDeadlinesScreenKeys._();

  static const add = Key('piva-deadline-add');
  static Key row(String key) => ValueKey('piva-deadline-row-$key');
  static Key check(String key) => ValueKey('piva-deadline-check-$key');
}

/// *Tutte le scadenze* (`/piva/deadlines`): the whole calendar in three sections,
/// *Da versare* (due and overdue), *Passate, non registrate* and *Pagate*. A row
/// says by its sign where the figure comes from (the lamp, a filled dot, a hollow
/// one, a dashed one, a check), what it is, its day and kind, the amount, and
/// carries the key that marks it paid; touching it opens its sheet, and the +
/// of the head adds a deadline. [now] pins today for a test.
class PivaDeadlinesScreen extends ConsumerWidget {
  const PivaDeadlinesScreen({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final profileAsync = ref.watch(pivaProfileProvider);
    final paymentsAsync = ref.watch(pivaPaymentsProvider);
    final txnsAsync = ref.watch(pivaTransactionsProvider);
    final profile = profileAsync.value;
    final payments = paymentsAsync.value;
    final txns = txnsAsync.value;
    final calendar = profile == null || payments == null || txns == null
        ? null
        : PivaCalendar(
            profile: profile,
            payments: payments,
            txns: txns,
            now: now ?? DateTime.now(),
          );
    final failed = [
      profileAsync,
      paymentsAsync,
      txnsAsync,
    ].where((a) => a.hasError).firstOrNull;

    Widget body() {
      if (calendar == null) {
        return failed != null
            ? _Message(
                l10n.txError(
                  errorText(context, failed.error!, failed.stackTrace),
                ),
                lamp: true,
              )
            : profileAsync.hasValue && profile == null
            ? _Message(l10n.pivaDlEmpty)
            : const Center(child: CircularProgressIndicator());
      }
      if (calendar.rows.isEmpty) return _Message(l10n.pivaDlEmpty);
      final s = deadlineSections(calendar.rows, calendar.now);
      return ListView(
        padding: EdgeInsets.fromLTRB(
          kPivaMargin,
          0,
          kPivaMargin,
          32 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          if (s.toPay.isNotEmpty)
            _Section(l10n.pivaDlGroupDue, s.toPay, calendar),
          if (s.unrecorded.isNotEmpty)
            _Section(l10n.pivaDlGroupUnrecorded, s.unrecorded, calendar),
          if (s.paid.isNotEmpty)
            _Section(l10n.pivaDlGroupPaid, s.paid, calendar),
        ],
      );
    }

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: InstrumentHeader(
                title: l10n.pivaDlTitle,
                trailing: RoundKey(
                  key: PivaDeadlinesScreenKeys.add,
                  icon: Icons.add,
                  label: l10n.pivaDlAdd,
                  size: 36,
                  tone: RoundKeyTone.light,
                  onPressed: calendar == null
                      ? null
                      : () => calendar.open(context),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                ),
                child: body(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.lamp = false});

  final String text;
  final bool lamp;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: StrumentoText.detail.copyWith(
            color: lamp ? t.lampText : t.soft,
          ),
        ),
      ),
    );
  }
}

/// A heading with how many rows are under it, then the rows.
class _Section extends StatelessWidget {
  const _Section(this.title, this.rows, this.calendar);

  final String title;
  final List<PivaDeadline> rows;
  final PivaCalendar calendar;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.label.copyWith(color: t.soft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: Text(title, style: soft)),
              ),
              Text('${rows.length}', style: soft),
            ],
          ),
        ),
        for (final r in rows)
          _Row(
            key: PivaDeadlinesScreenKeys.row(r.paymentId ?? r.key),
            row: r,
            calendar: calendar,
          ),
      ],
    );
  }
}

/// One deadline: its sign, its name, "16 dicembre, ufficiale" (or "Pagata il 30
/// novembre"), the amount, and the key that marks it paid. The whole row opens
/// the sheet.
class _Row extends ConsumerWidget {
  const _Row({super.key, required this.row, required this.calendar});

  final PivaDeadline row;
  final PivaCalendar calendar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final now = calendar.now;
    final sign = deadlineSign(row, now);
    final paid = sign == DeadlineSign.paid;
    final due = row.dueDate;
    final kind = row.estimated ? l10n.pivaKindEstimate : l10n.pivaKindOfficial;
    final sub = paid
        ? l10n.pivaDlPaidOn(
            pivaDay(
              row.paidDate!,
              locale,
              year: dayShowsYear(row.paidDate!, now),
            ),
          )
        : [
            due == null
                ? l10n.pivaDlNoDate
                : pivaDay(
                    due,
                    locale,
                    year: dayShowsYear(
                      due,
                      now,
                      past: sign == DeadlineSign.unrecorded,
                    ),
                  ),
            kind,
            if (isPassThrough(row)) l10n.pivaDlPassThrough,
          ].join(', ');
    final soft = StrumentoText.detail.copyWith(color: t.soft);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => calendar.open(context, deadline: row),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: t.soft.withValues(alpha: 0.2)),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 57),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                // the words are one node (opens the sheet); the check key
                // beside them is its own, so a screen reader keeps both
                Expanded(
                  child: MergeSemantics(
                    child: Semantics(
                      button: true,
                      onTap: () => calendar.open(context, deadline: row),
                      child: Row(
                        children: [
                          SizedBox(
                            width: kPivaMargin,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: PivaSignMark(sign),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pivaNoBreak(row.label),
                                  style: StrumentoText.value.copyWith(
                                    color: t.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(sub, style: soft),
                                if (row.note.isNotEmpty)
                                  Text(row.note, style: soft),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            plainMoney(currency, row.amount),
                            style: StrumentoText.value.copyWith(
                              color: paid ? t.soft : t.ink,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (showsMarkPaid(row, now)) ...[
                  const SizedBox(width: 6),
                  RoundKey(
                    key: PivaDeadlinesScreenKeys.check(
                      row.paymentId ?? row.key,
                    ),
                    icon: Icons.check,
                    label: '${l10n.pivaDlMarkPaid}: ${row.label}',
                    size: 36,
                    tone: RoundKeyTone.light,
                    onSheet: true,
                    onPressed: () => calendar.markPaid(context, ref, row),
                  ),
                ] else
                  const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
