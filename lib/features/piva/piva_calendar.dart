import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/piva/piva_deadline_sheet.dart';
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The calendar of the Partita IVA screens and what they do with a row of it: the
/// engine's [deadlines] over what the providers hold, the sheet that edits one
/// and the one-tap write that marks one paid. The Scadenze tab and "Tutte le
/// scadenze" share it, so a deadline is opened and paid the same way from both.
class PivaCalendar {
  PivaCalendar({
    required this.profile,
    required this.payments,
    required this.txns,
    required this.now,
  }) : rows = deadlines(profile, txns, payments, now);

  final PivaProfileData profile;
  final List<PivaPaymentData> payments;
  final List<Transaction> txns;

  /// Today: the screens read one clock per build.
  final DateTime now;

  /// The engine's calendar, every row (paid ones too).
  final List<PivaDeadline> rows;

  /// The sheet of a row ([deadline] null: a new one). Whether the row can go back
  /// to its estimate is asked once, here, as the sheet opens.
  void open(
    BuildContext context, {
    PivaDeadline? deadline,
    bool markPaid = false,
  }) {
    final canRevert =
        deadline != null &&
        canRevertToEstimate(profile, txns, payments, deadline, now);
    showAppSheet(
      context,
      isScrollControlled: true,
      builder: (_) => PivaDeadlineSheet(
        deadline: deadline,
        markPaid: markPaid,
        canRevert: canRevert,
        now: now,
      ),
    );
  }

  /// "Segna pagata": an official row is written at once (paid today, and a toast
  /// that says so and undoes it); an estimate opens the sheet on its amount with
  /// "Pagata" on, because saving freezes the estimate as the official amount.
  Future<void> markPaid(
    BuildContext context,
    WidgetRef ref,
    PivaDeadline row,
  ) async {
    if (row.estimated) {
      open(context, deadline: row, markPaid: true);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final finance = ref.read(financeServiceProvider);
    // ponytail: paid on the day the screen was built; a screen left open past
    // midnight writes yesterday (a rebuild re-reads the clock).
    Future<bool> write(DateTime? paidDate) async {
      try {
        await finance.savePivaPayment(
          id: row.paymentId,
          key: row.key,
          kind: row.kind,
          label: row.label,
          dueDate: row.dueDate,
          amount: row.amount,
          paidDate: paidDate,
          note: row.note,
        );
        return true;
      } catch (e, st) {
        if (context.mounted) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              instrumentToast(
                context,
                l10n.pivaDlSaveError(errorText(context, e, st)),
              ),
            );
        }
        return false;
      }
    }

    // built before the write: the row that was touched moves to another section
    // when the stream answers, and its context is gone by the time we are back
    final toast = instrumentToast(
      context,
      l10n.pivaDlMarkedPaid,
      undo: () => write(null),
    );
    if (!await write(now)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(toast);
  }
}
