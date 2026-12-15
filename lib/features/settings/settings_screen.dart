import 'dart:io';

import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/budget/widgets/budget_disc.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart';
import 'package:budgetti/features/import/import_preview_screen.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/profile/avatar_disc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// *Impostazioni* (`KitImpostazioni.png`): the profile on top, the four counts of
/// what the owner keeps (categories, tags, accounts, Partita IVA) as tiles that
/// open their lists, the QIF import, and the list of subpages. The counts are
/// the live providers: a dash until they have answered, never a zero.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _sourceUrl = 'https://github.com/devilteo911/budgetti';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final profile = ref.watch(userProfileProvider).value;
    final name = (profile?['username'] as String?)?.isNotEmpty == true
        ? profile!['username'] as String
        : l10n.authUser;
    final email = profile?['email'] as String? ?? '';

    String count(AsyncValue<List<Object?>> list) =>
        list.hasValue ? '${list.requireValue.length}' : '—';
    final piva = ref.watch(pivaProfileProvider);

    // the board's value: the module's 16, semibold, in tiles inset by 14
    final valueStyle = StrumentoText.value.copyWith(
      fontWeight: FontWeight.w600,
      height: 1.3,
    );
    Widget tile(String label, String value, VoidCallback onTap) =>
        InstrumentTile(
          label: label,
          value: value,
          height: 66,
          valueStyle: valueStyle,
          inset: 14,
          onPressed: onTap,
        );

    final chevron = Icon(Icons.chevron_right, size: 22, color: t.soft);

    final head = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onPressed: () => context.push('/settings/profile'),
            pressedScale: 0.98,
            builder: (context, pressed) => Semantics(
              button: true,
              label: email.isEmpty ? name : '$name, $email',
              excludeSemantics: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.screen,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 18, 16),
                  child: Row(
                    children: [
                      AvatarDisc(
                        name: name,
                        imagePath: profile?['avatar_url'] as String?,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: StrumentoText.name.copyWith(
                                color: t.ink,
                                height: 1.2,
                              ),
                            ),
                            if (email.isNotEmpty)
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: StrumentoText.label.copyWith(
                                  color: t.soft,
                                  height: 1.3,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 22, color: t.soft),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: tile(
                  l10n.setCategories,
                  count(ref.watch(categoriesProvider)),
                  () => context.push('/settings/categories'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: tile(
                  l10n.setTags,
                  count(ref.watch(tagsProvider)),
                  () => context.push('/settings/tags'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: tile(
                  l10n.setWallets,
                  count(ref.watch(accountsProvider)),
                  () => context.push('/settings/wallets'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: tile(
                  l10n.pivaTitle,
                  !piva.hasValue
                      ? '—'
                      : piva.requireValue != null
                      ? pivaForfettario
                      : l10n.setPivaNotSet,
                  () => context.push('/piva'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          tile(
            l10n.setImportQuicken,
            l10n.setImportQuickenSubtitle,
            () => _importQif(context, ref),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );

    final list = Padding(
      padding: EdgeInsets.fromLTRB(22, 6, 22, DockMetrics.clearance(context)),
      child: Column(
        children: [
          InstrumentRow(
            title: l10n.setAppearance,
            subtitle: l10n.setAppearanceSubtitle,
            leading: BudgetDisc(icon: Icons.contrast),
            trailing: chevron,
            onTap: () => context.push('/settings/appearance'),
          ),
          InstrumentRow(
            title: l10n.setPreferences,
            subtitle: l10n.setPreferencesSubtitle,
            leading: BudgetDisc(icon: Icons.wb_sunny_outlined),
            trailing: chevron,
            onTap: () => context.push('/settings/preferences'),
          ),
          InstrumentRow(
            title: l10n.setIntegrationsBackup,
            subtitle: l10n.setIntegrationsBackupSubtitle,
            leading: BudgetDisc(icon: Icons.cloud_upload_outlined),
            trailing: chevron,
            onTap: () => context.push('/settings/integrations'),
          ),
          InstrumentRow(
            title: l10n.setSourceCode,
            subtitle: l10n.setSourceCodeSubtitle,
            leading: BudgetDisc(icon: Icons.insert_drive_file_outlined),
            trailing: chevron,
            onTap: () => launchUrl(
              Uri.parse(_sourceUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
          InstrumentRow(
            title: l10n.setSignOut,
            leading: SizedBox.square(
              dimension: 36,
              child: Icon(Icons.logout, size: 20, color: t.ink),
            ),
            hairline: false,
            onTap: () => ref.read(authServiceProvider).logout(),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: InstrumentHeader(title: l10n.setSettings, back: false),
            ),
            SliverToBoxAdapter(child: head),
            SliverFillRemaining(
              hasScrollBody: false,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: list,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _importQif(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || !context.mounted) return;

    final file = File(result.files.single.path!);
    if (!file.path.toLowerCase().endsWith('.qif')) {
      ScaffoldMessenger.of(context).showSnackBar(
        instrumentToast(
          context,
          context.l10n.setSelectQifFile,
          clearance: DockMetrics.clearance(context),
        ),
      );
      return;
    }

    final transactions = await ref
        .read(importServiceProvider)
        .parseQifFile(file);
    if (!context.mounted) return;

    final byId = {for (final t in transactions) t.id: t};
    var imported = 0;
    final done = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        builder: (_) => ImportPreviewScreen(
          rows: [
            for (final t in transactions)
              ImportRow(
                id: t.id,
                description: t.description,
                date: t.date,
                amount: t.amount,
                category: t.category,
              ),
          ],
          onConfirm: (kept, accountId) async {
            await ref.read(financeServiceProvider).addTransactions([
              for (final r in kept) byId[r.id]!.copyWith(accountId: accountId),
            ]);
            imported = kept.length;
          },
        ),
      ),
    );
    if (done == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          instrumentToast(
            context,
            context.l10n.importSuccess(imported),
            clearance: DockMetrics.clearance(context),
          ),
        );
    }
  }
}
