import 'package:budgetti/core/auth_rules.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_rules.dart' show balancedBreak;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/core/widgets/pb_server_sheet.dart';
import 'package:budgetti/features/auth/widgets/auth_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart' as pb;

/// The sign-in (`Accesso.png`): the home with its lamp out above, the fields in
/// one sheet below. When the server does not answer the sheet turns into the
/// server's address, so the way to correct it is where the failure was.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _host = TextEditingController();
  final _port = TextEditingController();
  bool _loading = false;
  bool _shown = false;
  bool _unreachable = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_email, _password]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_email, _password, _host, _port]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _url => ref.read(persistenceServiceProvider).getServerUrl();

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(instrumentToast(context, message, clearance: 16));

  Future<void> _submit() async {
    if (_loading || !canSignIn(_email.text, _password.text)) return;
    setState(() => _loading = true);
    try {
      // The account is pre-created in PocketBase; this is the only login per
      // device. The router redirect (refreshed by the auth notifier) takes
      // over navigation to the sync choice / dashboard on success.
      await ref
          .read(authServiceProvider)
          .login(_email.text.trim(), _password.text.trim());
    } catch (e, st) {
      if (!mounted) return;
      if (classifyError(e) == ErrorKind.network) {
        debugPrint('login: server not answering: $e');
        final (host, port) = pbHostPort(_url);
        _host.text = host;
        _port.text = port;
        setState(() => _unreachable = true);
      } else {
        // the server answered, so whatever it said, it is not the silent one
        setState(() => _unreachable = false);
        _toast(
          e is pb.ClientException
              ? (e.response['message'] as String?) ??
                    context.l10n.authLoginFailed
              : errorText(context, e, st),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _tryAgain() async {
    await savePbServer(ref, _host.text.trim(), _port.text.trim());
    if (mounted) await _submit();
  }

  Future<void> _editServer() async {
    if (_loading) return;
    if (await showPbServerSheet(context, ref) && mounted) {
      // the fields of the unreachable sheet follow what was just saved
      final (host, port) = pbHostPort(_url);
      _host.text = host;
      _port.text = port;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final url = _url;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              AuthHeader(
                host: serverHost(url),
                silent: _unreachable,
                onServer: _editServer,
              ),
              // What the keyboard takes comes out of this: it is clipped, not
              // squeezed, so the instrument keeps its proportions.
              Expanded(
                child: ClipRect(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 36, 22, 0),
                        child: _unreachable
                            ? _Silence(address: serverAddress(url))
                            : const _LampOut(),
                      ),
                    ),
                  ),
                ),
              ),
              AuthSheet(
                // the head's height off the window: past that the sheet scrolls
                maxHeight: (box.maxHeight - 64).clamp(0, double.infinity),
                title: _unreachable ? l10n.authServerSheet : l10n.authLogIn,
                children: _unreachable
                    ? [
                        Row(
                          children: [
                            Expanded(
                              child: AuthFieldGroup(
                                lines: [
                                  AuthLine(
                                    key: AuthKeys.host,
                                    controller: _host,
                                    hint: l10n.setPbHost,
                                    keyboardType: TextInputType.url,
                                    textInputAction: TextInputAction.next,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 80,
                              child: AuthFieldGroup(
                                lines: [
                                  AuthLine(
                                    key: AuthKeys.port,
                                    controller: _port,
                                    hint: l10n.setPbPort,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _tryAgain(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.authServerHint,
                          style: StrumentoText.label.copyWith(
                            fontSize: 12.5,
                            color: t.soft,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Flexible(
                              flex: 5,
                              child: BarButton(
                                key: AuthKeys.back,
                                label: l10n.authBack,
                                tone: BarButtonTone.secondary,
                                onSheet: true,
                                wide: true,
                                onPressed: _loading
                                    ? null
                                    : () =>
                                          setState(() => _unreachable = false),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              flex: 7,
                              child: BarButton(
                                key: AuthKeys.tryAgain,
                                label: l10n.authTryAgain,
                                tone: BarButtonTone.dark,
                                wide: true,
                                busy: _loading,
                                onPressed: _tryAgain,
                              ),
                            ),
                          ],
                        ),
                      ]
                    : [
                        AuthFieldGroup(
                          lines: [
                            AuthLine(
                              key: AuthKeys.email,
                              controller: _email,
                              hint: l10n.authEmail,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                            ),
                            AuthLine(
                              key: AuthKeys.password,
                              controller: _password,
                              hint: l10n.authPassword,
                              obscure: !_shown,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onSubmitted: (_) => _submit(),
                              trailing: _ShowKey(
                                shown: _shown,
                                onTap: () => setState(() => _shown = !_shown),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        BarButton(
                          key: AuthKeys.signIn,
                          label: l10n.authLogIn,
                          wide: true,
                          busy: _loading,
                          onPressed: canSignIn(_email.text, _password.text)
                              ? _submit
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.authSameCredentials,
                          textAlign: TextAlign.center,
                          style: StrumentoText.label.copyWith(
                            fontSize: 12.5,
                            color: t.soft,
                          ),
                        ),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Mostra" / "Nascondi": a word, not an eye.
class _ShowKey extends StatelessWidget {
  const _ShowKey({required this.shown, required this.onTap});

  final bool shown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return GestureDetector(
      key: AuthKeys.show,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 0, 14),
        child: Text(
          shown ? context.l10n.authHide : context.l10n.authShow,
          style: StrumentoText.label.copyWith(color: t.soft),
        ),
      ),
    );
  }
}

/// The home with its lamp out: the balance in dashes, the month's scale with no
/// light. It is what the app will be once the owner is in.
class _LampOut extends StatelessWidget {
  const _LampOut();

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.authBalanceOff,
          style: StrumentoText.label.copyWith(color: t.soft),
        ),
        const SizedBox(height: 22),
        Text.rich(
          TextSpan(
            text: '––.–––',
            children: [
              // the cents and the currency are small, as in the Home's figure
              TextSpan(
                text: ',––€',
                style: TextStyle(fontSize: 28, letterSpacing: -1),
              ),
            ],
          ),
          style: StrumentoText.figureBoard.copyWith(
            height: 1,
            color: t.soft.withValues(alpha: 0.3),
          ),
        ),
        const SizedBox(height: 12),
        // the month's scale and the bar it stands on, both with no light
        SizedBox(
          height: 26,
          child: Stack(
            children: [
              const TickRuler(count: 31, filled: 0, weekly: true),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.soft.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What the screen says once the server does not answer: where it looked, and
/// that it did not.
class _Silence extends StatelessWidget {
  const _Silence({required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(address, style: StrumentoText.label.copyWith(color: t.soft)),
        const SizedBox(height: 10),
        Text(
          balancedBreak(context.l10n.authServerDownTitle),
          style: StrumentoText.figure.copyWith(
            fontSize: 38,
            letterSpacing: -1.5,
            height: 1.08,
            color: t.ink,
          ),
        ),
      ],
    );
  }
}
