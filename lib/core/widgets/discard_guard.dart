import 'package:flutter/material.dart';

import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';

/// Wraps a form modal so that dismissing it with unsaved edits asks first.
///
/// The sheets are dismissed by a swipe, a barrier tap or the system back
/// gesture as readily as by the Cancel button, and every one of them dropped a
/// half-typed form silently.
///
/// [isDirty] is a callback rather than a value so the modal can compare against
/// whatever snapshot it took when it opened. `canPop` is read at every build,
/// so a form whose fields are not rebuilt by typing must `setState` when one
/// changes (the sheets of typed fields do).
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({super.key, required this.isDirty, required this.child});

  final bool Function() isDirty;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Evaluated on every build, so a clean form still pops instantly.
      canPop: !isDirty(),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmDiscard(context)) navigator.pop();
      },
      child: child,
    );
  }
}

/// "Scartare le modifiche?" — true if the user says yes. The one question every
/// sheet and form asks before it drops what was typed.
Future<bool> confirmDiscard(BuildContext context) {
  final l10n = context.l10n;
  return showConfirmSheet(
    context,
    title: l10n.commonDiscardTitle,
    body: l10n.commonDiscardBody,
    cancelLabel: l10n.commonKeepEditing,
    confirmLabel: l10n.commonDiscard,
  );
}
