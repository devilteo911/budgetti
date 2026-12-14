import 'package:flutter/material.dart';

/// Every modal bottom sheet in the app goes through here.
///
/// The call sites each re-specified `backgroundColor` and a top radius — at
/// three different radii, none of them the one `bottomSheetTheme` declares —
/// and half of them forgot `useRootNavigator`, which lets the shell's bottom
/// nav bar paint over the sheet. Both are settled here; only genuinely
/// per-sheet behaviour stays a parameter.
///
/// The field focused underneath is let go first: on close the route below would
/// hand the focus back and raise the keyboard over what the owner taps next.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,

  /// Let the sheet grow past half the screen — forms and long lists. A sheet
  /// that can grow that far also stays clear of the status bar: left alone it
  /// extends under the clock and draws its drag handle in that row.
  bool isScrollControlled = false,

  /// The theme's drag pill. Sheets that draw their own must leave this off.
  bool showDragHandle = false,
  BoxConstraints? constraints,
  bool useSafeArea = false,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: isScrollControlled,
    showDragHandle: showDragHandle,
    constraints: constraints,
    useSafeArea: useSafeArea || isScrollControlled,
    builder: builder,
  );
}
