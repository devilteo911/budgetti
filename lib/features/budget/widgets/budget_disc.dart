import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The pale disc of the Budget board: a category's icon (or a mark of an entry)
/// in the ink, never in a colour of its own. 36 across, the ink a fourteenth
/// of the way in on whatever surface it stands (the white sheet, the dark one).
class BudgetDisc extends StatelessWidget {
  const BudgetDisc({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.ink.withValues(alpha: 0.07),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 36,
        child: Icon(icon, size: 17, color: t.ink),
      ),
    );
  }
}
