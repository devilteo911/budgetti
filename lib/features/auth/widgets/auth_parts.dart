import 'package:budgetti/core/auth_rules.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart' show sheetBottomPadding;
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:flutter/material.dart';

/// What a test finds on the sign-in and the first-sync screens by.
class AuthKeys {
  AuthKeys._();

  static const email = Key('auth-email');
  static const password = Key('auth-password');
  static const show = Key('auth-show');
  static const signIn = Key('auth-sign-in');
  static const server = Key('auth-server');
  static const host = Key('auth-host');
  static const port = Key('auth-port');
  static const back = Key('auth-back');
  static const tryAgain = Key('auth-try-again');
  static const name = Key('auth-name');
  static const start = Key('auth-start');
  static const useServer = Key('auth-use-server');
  static const upload = Key('auth-upload');
  static const restore = Key('auth-restore');
  static const later = Key('auth-later');
  static const retry = Key('auth-retry');
}

/// The head of the sign-in: the name of the app and, at the right, the server it
/// talks to with its lamp (lit, and saying so, once it does not answer). It is a
/// key: it opens the server's address.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.host,
    required this.silent,
    required this.onServer,
  });

  /// The host to show; empty while no server is stored.
  final String host;
  final bool silent;
  final VoidCallback onServer;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final said = silent
        ? l10n.authServerSilent
        : host.isEmpty
        ? l10n.authSetServer
        : host;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 10, 0),
      child: Row(
        children: [
          Text(
            'budgetti',
            style: StrumentoText.value.copyWith(
              fontWeight: FontWeight.w600,
              color: t.ink,
            ),
          ),
          const Spacer(),
          Semantics(
            button: true,
            label: said,
            onTap: onServer,
            excludeSemantics: true,
            child: GestureDetector(
              key: AuthKeys.server,
              behavior: HitTestBehavior.opaque,
              onTap: onServer,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      said,
                      style: StrumentoText.label.copyWith(
                        fontSize: 12.5,
                        color: silent ? t.lampText : t.soft,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Lamp(on: silent),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The white sheet at the foot of the sign-in: the field group, the key and one
/// line of say. It rises with the keyboard; the screen above it gives way, and
/// on a window too short for both (landscape) the sheet scrolls.
class AuthSheet extends StatelessWidget {
  const AuthSheet({
    super.key,
    required this.title,
    required this.children,
    required this.maxHeight,
  });

  final String title;
  final List<Widget> children;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            22,
            22,
            22,
            sheetBottomPadding(context) + 4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: StrumentoText.name.copyWith(color: t.ink, fontSize: 22),
              ),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// One rounded block of one-line fields with a hairline between them: the
/// sign-in's email and password are one group, the name a group of one.
class AuthFieldGroup extends StatelessWidget {
  const AuthFieldGroup({super.key, required this.lines, this.onSheet = true});

  final List<Widget> lines;

  /// On the white sheet (a step off it), not on the grey body.
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: onSheet ? t.sheetTile : t.tile,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          for (final (i, line) in lines.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 18,
                endIndent: 18,
                color: t.soft.withValues(alpha: 0.18),
              ),
            line,
          ],
        ],
      ),
    );
  }
}

/// A line of a field group: no frame of its own, the amber caret, what it
/// suggests in the soft colour while it is empty.
class AuthLine extends StatelessWidget {
  const AuthLine({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints,
    this.capitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// A word at the right ("Mostra").
  final Widget? trailing;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final text = StrumentoText.text.copyWith(
      fontSize: 16,
      color: t.ink,
      height: 1.3,
    );
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                obscureText: obscure,
                keyboardType: keyboardType,
                textInputAction: textInputAction,
                textCapitalization: capitalization,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: autofillHints,
                cursorColor: t.amber,
                cursorWidth: 2,
                style: text,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: hint,
                  hintStyle: text.copyWith(color: t.soft),
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// The name asked, as the board has it twice: after the download starts and on
/// its own screen. One line, not a box; the note under it turns into the refusal
/// (in the lamp's colour) until the next touch.
class AuthNameField extends StatelessWidget {
  const AuthNameField({
    super.key,
    required this.controller,
    required this.refused,
    required this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool refused;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFieldGroup(
          onSheet: false,
          lines: [
            AuthLine(
              key: AuthKeys.name,
              controller: controller,
              hint: l10n.authNameHint,
              capitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.givenName],
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            refused
                ? l10n.authNameMinLength(kUsernameMinLength)
                : l10n.authNameNote,
            style: StrumentoText.label.copyWith(
              fontSize: 12.5,
              color: refused ? t.lampText : t.soft,
            ),
          ),
        ),
      ],
    );
  }
}
