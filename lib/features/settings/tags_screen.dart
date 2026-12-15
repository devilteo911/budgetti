import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/budget/widgets/budget_disc.dart';
import 'package:budgetti/features/settings/widgets/manage_page.dart';
import 'package:budgetti/features/transactions/widgets/add_parts.dart'
    show DescriptionTile;
import 'package:budgetti/models/tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// What a test finds in the list of tags by.
class TagKeys {
  TagKeys._();

  static const add = Key('tags-add');
  static const restore = Key('tags-restore');
  static Key row(String id) => ValueKey('tag-row-$id');
  static Key delete(String id) => ValueKey('tag-delete-$id');
}

/// What a test finds in the tag sheet by.
class TagSheetKeys {
  TagSheetKeys._();

  static const name = Key('tag-name');
  static const save = Key('tag-save');
}

/// *Tag*: a row a tag, the trash key at its end asking before it deletes, and the
/// sheet that creates one (the plus) or renames one (a touch on the row). No
/// colour to choose and none drawn (ADR 0002): the tag is its name.
class TagsScreen extends ConsumerWidget {
  const TagsScreen({super.key});

  void _edit(BuildContext context, [Tag? tag]) => showAppSheet<void>(
    context,
    isScrollControlled: true,
    enableDrag: false,
    builder: (_) => _TagSheet(tag: tag),
  );

  Future<void> _delete(BuildContext context, WidgetRef ref, Tag tag) async {
    final l10n = context.l10n;
    final yes = await showConfirmSheet(
      context,
      title: l10n.setDeleteTagTitle,
      body: l10n.setDeleteConfirmBody(tag.name),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
    );
    if (yes) await ref.read(financeServiceProvider).deleteTag(tag.id);
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(financeServiceProvider);
    // no question: it only brings back what was deleted, and says what came
    final revived = await service.restoreDefaultTags();
    if (!context.mounted) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        instrumentToast(
          context,
          revived == 0 ? l10n.setNothingToRestore : l10n.setTagsRestored,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final async = ref.watch(tagsProvider);
    final tags = async.value;

    return ManagePage(
      title: l10n.setTags,
      addLabel: l10n.setNewTag,
      addKey: TagKeys.add,
      onAdd: () => _edit(context),
      child: tags == null
          ? async.hasError
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: ErrorState(
                      error: async.error!,
                      compact: true,
                      onRetry: () => ref.invalidate(tagsProvider),
                    ),
                  )
                : const SheetSkeleton()
          : ListView(
              padding: EdgeInsets.fromLTRB(
                22,
                6,
                22,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (tags.isEmpty)
                  ManageEmpty(text: l10n.setNoTags)
                else
                  for (var i = 0; i < tags.length; i++)
                    Column(
                      key: TagKeys.row(tags[i].id),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InstrumentRow(
                                title: tags[i].name,
                                leading: const BudgetDisc(
                                  icon: Icons.sell_outlined,
                                ),
                                vertical: 8,
                                hairline: false,
                                onTap: () => _edit(context, tags[i]),
                              ),
                            ),
                            RoundKey(
                              key: TagKeys.delete(tags[i].id),
                              icon: Icons.delete_outline,
                              label: l10n.commonDelete,
                              size: 34,
                              tone: RoundKeyTone.light,
                              onSheet: true,
                              onPressed: () => _delete(context, ref, tags[i]),
                            ),
                          ],
                        ),
                        // under the last row too, as the board has it
                        ColoredBox(
                          color: t.ink.withValues(alpha: 0.1),
                          child: const SizedBox(
                            height: 1,
                            width: double.infinity,
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 18),
                BarButton(
                  key: TagKeys.restore,
                  label: l10n.setRestoreDefaults,
                  tone: BarButtonTone.secondary,
                  wide: true,
                  onSheet: true,
                  onPressed: () => _restore(context, ref),
                ),
              ],
            ),
    );
  }
}

/// *Nuovo tag* / *Modifica tag*: a title, the name as a tile, and the amber key
/// that writes it. Letting it go with a typed change asks first.
class _TagSheet extends ConsumerStatefulWidget {
  const _TagSheet({this.tag});

  final Tag? tag;

  @override
  ConsumerState<_TagSheet> createState() => _TagSheetState();
}

class _TagSheetState extends ConsumerState<_TagSheet> {
  late final _name = TextEditingController(text: widget.tag?.name ?? '');
  final _focus = FocusNode();
  late final String _openedWith = _name.text;
  bool _missing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _missing = true);
      return;
    }
    final old = widget.tag;
    final service = ref.read(financeServiceProvider);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final tag = Tag(
        id: old?.id ?? const Uuid().v4(),
        // the service stamps the owner
        userId: old?.userId ?? '',
        name: name,
        // the colour an existing tag has is kept, never asked for
        colorHex: old?.colorHex ?? newItemColorHex,
      );
      if (old == null) {
        await service.addTag(tag);
      } else {
        await service.updateTag(tag);
      }
      navigator.pop();
    } catch (e, st) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            instrumentToast(
              context,
              context.l10n.txError(errorText(context, e, st)),
            ),
          );
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return DiscardGuard(
      isDirty: () => _name.text != _openedWith,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          0,
          22,
          MediaQuery.viewInsetsOf(context).bottom + sheetBottomPadding(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 18),
            Text(
              widget.tag == null ? l10n.setNewTag : l10n.setEditTag,
              style: StrumentoText.name.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            DescriptionTile(
              fieldKey: TagSheetKeys.name,
              controller: _name,
              focus: _focus,
              label: l10n.setTagName,
              error: _missing ? l10n.setErrName : null,
              height: 66,
              autofocus: true,
              onSheet: true,
              onChanged: (_) => setState(() => _missing = false),
            ),
            const SizedBox(height: 16),
            BarButton(
              key: TagSheetKeys.save,
              label: widget.tag == null ? l10n.setCreateTag : l10n.setUpdateTag,
              wide: true,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
