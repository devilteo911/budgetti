import 'dart:io';

import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/profile/avatar_disc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// What a test finds on the screen by.
class ProfileKeys {
  ProfileKeys._();

  static const avatar = Key('profile-avatar');
}

/// *Profilo* (`KitImpostazioni.png`): the picture (or the letter), the name and
/// the e-mail on a white display with a calm lamp, and Esci at the foot, dark. The
/// picture is kept as a local file: a single user needs no cloud storage.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isLoading = false;

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(instrumentToast(context, message));
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );
    if (image == null) return;

    setState(() => _isLoading = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final dest = p.join(dir.path, 'avatar${p.extension(image.path)}');
      await File(image.path).copy(dest);
      await ref.read(persistenceServiceProvider).setAvatarPath(dest);
      ref.invalidate(userProfileProvider);
      if (mounted) _say(context.l10n.authAvatarUpdated);
    } catch (e) {
      if (mounted) {
        _say(context.l10n.authAvatarSaveError(errorText(context, e)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _isLoading = true);
    await ref.read(authServiceProvider).logout();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final profile = ref.watch(userProfileProvider).value;
    final username = (profile?['username'] as String?)?.isNotEmpty == true
        ? profile!['username'] as String
        : l10n.authUser;
    final email = profile?['email'] as String? ?? '';

    return Scaffold(
      body: SafeArea(
        // a window shorter than the content (landscape) scrolls, Esci stays at the
        // foot otherwise
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: InstrumentHeader(title: l10n.authProfileTitle),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.screen,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.setProfileAccount,
                                  style: StrumentoText.label.copyWith(
                                    color: t.soft,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              const Lamp(on: false),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Pressable(
                            key: ProfileKeys.avatar,
                            onPressed: _isLoading ? null : _pickAvatar,
                            pressedScale: 0.97,
                            builder: (context, pressed) => Semantics(
                              button: true,
                              label: l10n.setChangePicture,
                              excludeSemantics: true,
                              child: AvatarDisc(
                                name: username,
                                imagePath: profile?['avatar_url'] as String?,
                                size: 128,
                                camera: true,
                                busy: _isLoading,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StrumentoText.name.copyWith(
                              fontSize: 25,
                              color: t.ink,
                              height: 1.2,
                            ),
                          ),
                          if (email.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: StrumentoText.detail.copyWith(
                                color: t.soft,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 24, 14, 12),
                  child: BarButton(
                    label: l10n.authSignOut,
                    wide: true,
                    tone: BarButtonTone.dark,
                    onPressed: _isLoading ? null : _signOut,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
