import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/notice.dart';
import 'package:budgetti/core/widgets/pb_server_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart' show ClientException;

/// The *Errore* board: what happened, what is safe, the way to try again. A
/// server that does not answer lights the lamp over "Server irraggiungibile"
/// and offers *Cambia server* at the foot; any other fault says so in words and
/// never in the error's own text. What the phone holds is always said to stay
/// where it is: the app is offline-first, a read that fails changes nothing.
///
/// ponytail: the app's own screens read the phone's database, so the silent
/// server variant is reached by a fault that came over the network (a read of
/// the server added later); it is here because the board has it.
class ErrorState extends ConsumerWidget {
  const ErrorState({
    super.key,
    required this.error,
    required this.onRetry,
    this.compact = false,
    this.footClearance = 16,
  });

  final Object error;
  final VoidCallback onRetry;

  /// Inside a scrolling sheet: only the card, no foot to stand at, and no
  /// margin of its own (the sheet has one).
  final bool compact;

  /// How far the foot stands above the bottom edge (the Home's bar).
  final double footClearance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final kind = classifyError(error);
    final silent = kind == ErrorKind.network;
    return Padding(
      padding: compact
          ? EdgeInsets.zero
          // the board's card starts 108 dp from the top: a sixth of the screen
          : EdgeInsets.fromLTRB(14, 68, 14, footClearance),
      child: Column(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          InstrumentNotice(
            label: silent ? l10n.errConnection : l10n.errLabel,
            title: silent ? l10n.errServerUnreachable : l10n.errSomething,
            body: switch (kind) {
              ErrorKind.network => l10n.errServerUnreachableBody,
              ErrorKind.server =>
                '${l10n.errServer((error as ClientException).statusCode)} '
                    '${l10n.errSafe}',
              ErrorKind.unexpected => l10n.errSafe,
            },
            lamp: true,
            titleGap: 34,
            primary: l10n.commonRetry,
            onPrimary: onRetry,
          ),
          if (!compact) const Spacer(),
          if (silent && !compact)
            BarButton(
              label: l10n.errChangeServer,
              wide: true,
              tone: BarButtonTone.secondary,
              onPressed: () async {
                if (await showPbServerSheet(context, ref)) onRetry();
              },
            ),
        ],
      ),
    );
  }
}
