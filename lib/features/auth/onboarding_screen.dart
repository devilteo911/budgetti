import 'package:budgetti/core/auth_rules.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/features/auth/widgets/auth_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The name the home greets with, asked once: on its own when the first sync
/// ended without a download (that screen asks it while it waits). One line, as
/// wide as the sign-in's fields, and the amber key at the foot.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  bool _busy = false;
  bool _refused = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!usernameOk(_name.text)) {
      setState(() => _refused = true);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(persistenceServiceProvider).setUsername(_name.text.trim());
      ref.invalidate(userProfileProvider);
      if (mounted) context.go('/dashboard');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 56, 22, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.authNameTitle,
                      style: StrumentoText.title.copyWith(color: t.ink),
                    ),
                    const SizedBox(height: 24),
                    AuthNameField(
                      controller: _name,
                      refused: _refused,
                      onChanged: (_) {
                        if (_refused) setState(() => _refused = false);
                      },
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: BarButton(
                key: AuthKeys.start,
                label: context.l10n.authStart,
                wide: true,
                busy: _busy,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
