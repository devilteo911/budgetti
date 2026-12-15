import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:flutter/material.dart';

/// The colour a new category or tag is stored with. Nothing in the app draws it
/// any more (ADR 0002); the column is required (the web reads a category's
/// `colorSlot`, not this).
const newItemColorHex = 0xFF4CAF50;

/// The frame of the lists that Impostazioni opens (Conti, Categorie, Tag): the
/// head with its back key and the plus, an optional display, and the white sheet
/// that holds the list. Drawn without the bottom bar, as the boards have it.
class ManagePage extends StatelessWidget {
  const ManagePage({
    super.key,
    required this.title,
    required this.addLabel,
    required this.onAdd,
    required this.child,
    this.addKey,
    this.display,
  });

  final String title;

  /// What the plus is called for a screen reader.
  final String addLabel;
  final VoidCallback onAdd;
  final Key? addKey;

  /// A panel between the head and the sheet (the sum of the accounts).
  final Widget? display;

  /// What the sheet holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: InstrumentHeader(
                title: title,
                trailing: RoundKey(
                  key: addKey,
                  icon: Icons.add,
                  label: addLabel,
                  size: 36,
                  tone: RoundKeyTone.light,
                  onPressed: onAdd,
                ),
              ),
            ),
            if (display != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: display,
              ),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                ),
                child: SizedBox(width: double.infinity, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a list says when it is empty or could not be read: a word in the middle
/// of the sheet and, if given, the way to add the first one.
class ManageEmpty extends StatelessWidget {
  const ManageEmpty({
    super.key,
    required this.text,
    this.action,
    this.alert = false,
  });

  final String text;
  final Widget? action;

  /// The word is a failure, in the lamp colour.
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 24),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: StrumentoText.detail.copyWith(
              color: alert ? t.lampText : t.soft,
              height: 1.3,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ),
    );
  }
}
