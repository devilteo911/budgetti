import 'dart:io';

import 'package:budgetti/core/auth_rules.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/confirm_restore.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/auth/widgets/auth_parts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Post-login crossroads (`Accesso.png`, *Primo allineamento*): with both a
/// local ledger and a server in play, the owner decides which side is the truth
/// before any sync runs — pull the server's data, push this device's data,
/// restore a backup file, or leave it for later. The display sets the two
/// counts side by side and the right choice is already amber; one that makes no
/// sense is out. While a run is on, the same display counts it and the screen
/// asks the name the home will greet with.
class SyncSetupScreen extends ConsumerStatefulWidget {
  const SyncSetupScreen({super.key});

  @override
  ConsumerState<SyncSetupScreen> createState() => _SyncSetupScreenState();
}

class _SyncSetupScreenState extends ConsumerState<SyncSetupScreen> {
  Map<String, int>? _counts; // null = still loading
  bool _failed = false;
  Object? _failure; // why the counts did not come
  StackTrace? _failureStack;
  int _deviceTx = 0;

  /// 'download' | 'upload' | 'restore' while a run is on, else null.
  String? _working;
  bool _done = false;
  bool _transactionsStarted = false;
  int _fetched = 0;

  final _name = TextEditingController();
  bool _nameRefused = false;
  bool _startPressed = false;

  /// Whether this install still has to be told the owner's name: read once, so
  /// the field does not vanish the moment its answer is saved.
  late final bool _asksName;

  @override
  void initState() {
    super.initState();
    _asksName = ref.read(persistenceServiceProvider).getUsername().isEmpty;
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _counts = null;
      _failed = false;
    });
    final db = ref.read(databaseProvider);
    final local = await db
        .customSelect(
          'SELECT COUNT(*) AS c FROM transactions WHERE is_deleted = 0',
        )
        .getSingle();
    try {
      final counts = await ref.read(pocketbaseClientProvider).counts();
      if (!mounted) return;
      setState(() {
        _deviceTx = local.read<int>('c');
        _counts = counts;
      });
    } catch (e, st) {
      debugPrint('sync setup: counts failed: $e\n$st');
      if (!mounted) return;
      setState(() {
        _deviceTx = local.read<int>('c');
        _failed = true;
        _failure = e;
        _failureStack = st;
      });
    }
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(instrumentToast(context, message, clearance: 96));

  void _finish() {
    final hasUsername = ref
        .read(persistenceServiceProvider)
        .getUsername()
        .isNotEmpty;
    context.go(hasUsername ? '/dashboard' : '/onboarding');
  }

  void _invalidateFinance() {
    ref.invalidate(transactionsProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(tagsProvider);
    ref.invalidate(accountsProvider);
    ref.invalidate(budgetsProvider);
  }

  Future<void> _run(String action, Future<void> Function() task) async {
    setState(() {
      _working = action;
      _done = false;
      _transactionsStarted = false;
      _fetched = 0;
    });
    try {
      await task();
      _invalidateFinance();
      if (!mounted) return;
      setState(() => _done = true);
      // Named already (an earlier install, or the answer given meanwhile): on
      // to the home. Not yet: the key at the foot is the way in.
      if (ref.read(persistenceServiceProvider).getUsername().isNotEmpty) {
        _finish();
      }
    } catch (e, st) {
      if (!mounted) return;
      final label = switch (action) {
        'download' => context.l10n.authActionDownload,
        'upload' => context.l10n.authActionUpload,
        _ => context.l10n.authActionRestore,
      };
      setState(() {
        _working = null;
        _startPressed = false;
      });
      _toast(context.l10n.authActionFailed(label, errorText(context, e, st)));
    }
  }

  Future<void> _pullServer() => _run('download', () async {
    final s = await ref
        .read(pocketBaseSyncServiceProvider)
        .sync(
          full: true,
          push: false,
          onFetched: (collection, n) {
            if (!mounted || collection != 'transactions') return;
            setState(() {
              _transactionsStarted = true;
              _fetched = n;
            });
          },
        );
    if (s.error != null) throw Exception(s.error);
  });

  Future<void> _pushDevice() => _run('upload', () async {
    final s = await ref
        .read(pocketBaseSyncServiceProvider)
        .sync(full: true, pull: false);
    if (s.error != null) throw Exception(s.error);
  });

  Future<void> _restoreBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || !mounted) return;
    final file = File(result.files.single.path!);
    if (!await confirmRestore(context)) return;
    await _run('restore', () async {
      await ref.read(backupServiceProvider).importDatabase(file);
      // Claim restored rows for this user + re-arm the cursor, then upload.
      await ref.read(authServiceProvider).adoptLocalData();
      final s = await ref
          .read(pocketBaseSyncServiceProvider)
          .sync(full: true, pull: false);
      if (s.error != null) throw Exception(s.error);
    });
  }

  /// *Inizia*: the name is kept, and the home opens once the run is over.
  Future<void> _start() async {
    if (_startPressed) return;
    if (!usernameOk(_name.text)) {
      setState(() => _nameRefused = true);
      return;
    }
    setState(() => _startPressed = true);
    await ref.read(persistenceServiceProvider).setUsername(_name.text.trim());
    ref.invalidate(userProfileProvider);
    if (_done && mounted) _finish();
    // else _run goes on to the home when the run ends: the name is stored now
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counts = _counts;
    final serverRows = counts?.values.fold<int>(0, (a, b) => a + b) ?? 0;
    final serverTx = counts?['transactions'] ?? 0;
    final choice = syncChoice(
      serverRows: serverRows,
      deviceTransactions: _deviceTx,
    );
    final working = _working != null;
    final loading = counts == null && !_failed;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    final Widget display;
    if (working) {
      final reading = downloadReading(
        fetched: _done ? serverTx : _fetched,
        total: serverTx,
        ticks: _ticks,
      );
      final download = _working == 'download';
      display = _Panel(
        label: switch (_working) {
          'download' => l10n.authDownloading,
          'upload' => l10n.authUploading,
          _ => l10n.authRestoring,
        },
        body: download
            ? _Progress(
                shown: number.format(reading.shown),
                of: l10n.authOfTotal(number.format(serverTx)),
                lit: reading.lit,
              )
            : _Progress(
                // an upload says what it sends; a restore does not know yet
                shown: _working == 'upload' ? number.format(_deviceTx) : '––',
                of: '',
                lit: 0,
              ),
        caption: _done
            ? l10n.authAllDone
            : switch (_working) {
                'download' =>
                  _transactionsStarted
                      ? l10n.authDownloadMore
                      : l10n.authDownloadFirst,
                'upload' => l10n.authUploadCaption,
                _ => l10n.authRestoreCaption,
              },
      );
    } else {
      display = _Panel(
        label: l10n.authFirstAlignment,
        lamp: _failed,
        body: _Counts(
          server: loading || _failed ? null : number.format(serverTx),
          phone: loading || _failed ? null : number.format(_deviceTx),
          serverUnit: l10n.authTransactionsUnit(serverTx),
          phoneUnit: l10n.authTransactionsUnit(_deviceTx),
          serverLabel: l10n.authOnServer,
          phoneLabel: l10n.authOnPhone,
        ),
        caption: loading
            ? l10n.authCheckingServer
            : _failed
            // a refusal or a fault is said as it is, not as a silent server
            ? (classifyError(_failure!) == ErrorKind.network
                  ? l10n.authServerUnreachable
                  : errorText(context, _failure!, _failureStack))
            : switch (choice.caption) {
                SyncCaption.phoneEmpty => l10n.authCaptionPhoneEmpty,
                SyncCaption.serverEmpty => l10n.authCaptionServerEmpty,
                SyncCaption.both => l10n.authCaptionBoth,
                SyncCaption.none => l10n.authCaptionNone,
              },
      );
    }

    final later = _ChoiceTile(
      key: AuthKeys.later,
      icon: Icons.schedule,
      title: l10n.authContinueWithoutSync,
      subtitle: l10n.authContinueWithoutSyncSubtitle,
      onTap: _finish,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    display,
                    const SizedBox(height: 12),
                    if (working && _asksName) ...[
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 12),
                        child: Text(
                          l10n.authNameWhileWaiting,
                          style: StrumentoText.section.copyWith(
                            color: StrumentoTokens.of(context).ink,
                          ),
                        ),
                      ),
                      AuthNameField(
                        controller: _name,
                        refused: _nameRefused,
                        onChanged: (_) {
                          if (_nameRefused) {
                            setState(() => _nameRefused = false);
                          }
                        },
                        onSubmitted: (_) => _start(),
                      ),
                    ] else if (_failed)
                      _TileRow(
                        _ChoiceTile(
                          key: AuthKeys.retry,
                          icon: Icons.refresh,
                          title: l10n.commonRetry,
                          subtitle: l10n.authRetrySubtitle,
                          advised: true,
                          onTap: _load,
                        ),
                        later,
                      )
                    else if (!loading && !working) ...[
                      _TileRow(
                        _ChoiceTile(
                          key: AuthKeys.useServer,
                          icon: Icons.file_download_outlined,
                          title: l10n.authUseServerData,
                          subtitle: !choice.canDownload
                              ? l10n.authNothingToDownload
                              // only accounts and categories on the server
                              : serverTx == 0
                              ? l10n.authDownloadSetupSubtitle
                              : l10n.authUseServerDataSubtitle(serverTx),
                          advised: choice.advised == SyncPath.download,
                          onTap: choice.canDownload ? _pullServer : null,
                        ),
                        _ChoiceTile(
                          key: AuthKeys.upload,
                          icon: Icons.file_upload_outlined,
                          title: l10n.authUploadDeviceData,
                          subtitle: choice.canUpload
                              ? l10n.authUploadDeviceDataSubtitle(_deviceTx)
                              : l10n.authNothingToUpload,
                          advised: choice.advised == SyncPath.upload,
                          onTap: choice.canUpload ? _pushDevice : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _TileRow(
                        _ChoiceTile(
                          key: AuthKeys.restore,
                          icon: Icons.insert_drive_file_outlined,
                          title: l10n.authRestoreBackup,
                          subtitle: l10n.authRestoreBackupSubtitle,
                          onTap: _restoreBackup,
                        ),
                        later,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (working && _asksName)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                child: BarButton(
                  key: AuthKeys.start,
                  label: l10n.authStart,
                  wide: true,
                  busy: _startPressed,
                  onPressed: _start,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The ticks the download's ruler has.
const _ticks = 48;

/// The panel of the instrument, as `InstrumentDisplay` draws it, around what
/// this screen puts in it: a label with its lamp, a body, a hairline and a
/// caption.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.label,
    required this.body,
    required this.caption,
    this.lamp = false,
  });

  final String label;
  final Widget body;
  final String caption;
  final bool lamp;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.label.copyWith(color: t.soft);
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.screen,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(label, style: soft)),
                  Lamp(on: lamp),
                ],
              ),
              const SizedBox(height: 20),
              body,
              const SizedBox(height: 14),
              Divider(
                height: 1,
                thickness: 1,
                color: t.soft.withValues(alpha: 0.18),
              ),
              const SizedBox(height: 12),
              Text(caption, style: soft.copyWith(fontSize: 12.5)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The two counts, the server's and the phone's, with the arrow from one to the
/// other; dashes while they are not known.
class _Counts extends StatelessWidget {
  const _Counts({
    required this.server,
    required this.phone,
    required this.serverUnit,
    required this.phoneUnit,
    required this.serverLabel,
    required this.phoneLabel,
  });

  final String? server;
  final String? phone;
  final String serverUnit;
  final String phoneUnit;
  final String serverLabel;
  final String phoneLabel;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    Widget side(String label, String? figure, String unit) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: StrumentoText.label.copyWith(color: t.soft)),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              figure ?? '––',
              style: StrumentoText.figureSheet.copyWith(
                fontSize: 44,
                height: 1,
                letterSpacing: -2.2,
                // dashes, and a side with nothing on it, are dimmed: it is the
                // side with nothing to give
                color: figure == null || figure == '0'
                    ? t.soft.withValues(alpha: 0.4)
                    : t.ink,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(unit, style: StrumentoText.label.copyWith(color: t.soft)),
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        side(serverLabel, server, serverUnit),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.arrow_forward, size: 22, color: t.lamp),
        ),
        side(phoneLabel, phone, phoneUnit),
      ],
    );
  }
}

/// "812 di 1.248" and the ruler lit that far.
class _Progress extends StatelessWidget {
  const _Progress({required this.shown, required this.of, required this.lit});

  final String shown;
  final String of;
  final int lit;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              shown,
              style: StrumentoText.figureSheet.copyWith(
                fontSize: 56,
                height: 1,
                letterSpacing: -2.8,
                color: t.ink,
              ),
            ),
            if (of.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                of,
                style: StrumentoText.name.copyWith(
                  color: t.soft,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        TickRuler(count: _ticks, filled: lit),
      ],
    );
  }
}

/// Two tiles of the grid, side by side and the height of the taller.
class _TileRow extends StatelessWidget {
  const _TileRow(this.a, this.b);

  final Widget a;
  final Widget b;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: a),
        const SizedBox(width: 8),
        Expanded(child: b),
      ],
    ),
  );
}

/// One way to line the two sides up: a picture, the deed in bold and what it
/// comes to. The advised one is amber; one with nothing to do is faded and does
/// not answer.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.advised = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool advised;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final ink = advised ? t.onAmber : t.ink;
    final soft = advised ? t.onAmber.withValues(alpha: 0.72) : t.soft;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$title, $subtitle',
      excludeSemantics: true,
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Pressable(
          onPressed: onTap,
          pressedScale: 0.98,
          builder: (context, pressed) => DecoratedBox(
            decoration: BoxDecoration(
              color: advised ? t.amber : t.tile,
              borderRadius: BorderRadius.circular(22),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 137),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: soft),
                    const Spacer(),
                    Text(
                      title,
                      style: StrumentoText.value.copyWith(
                        fontWeight: FontWeight.w600,
                        color: ink,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: StrumentoText.label.copyWith(
                        fontSize: 11.5,
                        color: soft,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
