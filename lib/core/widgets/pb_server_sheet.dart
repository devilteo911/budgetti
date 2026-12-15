import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/widgets/instrument/fields_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const kDefaultPbHost = '192.168.0.144';
const kDefaultPbPort = '8090';

/// Server URL editor (a small sheet), shared by the login screen and Settings >
/// Integrations.
///
/// Login needs it too: with nothing stored, `PocketBase('')` can't reach any
/// backend, so login always fails — while the only screen that could fix the
/// URL sits behind that very login.
///
/// Retargeting the live client is the other half: the provider reads the URL
/// once at construction, so without this a freshly saved URL wouldn't take
/// effect until the next cold start.
///
/// It mutates `baseURL` rather than invalidating the provider on purpose —
/// rebuilding it would also rebuild [AuthService], and the router captured the
/// old instance's `changes` stream via `ref.read`, so login would no longer
/// trigger a redirect.
///
/// Returns true when a new URL was saved.
Future<bool> showPbServerSheet(BuildContext context, WidgetRef ref) async {
  final persistence = ref.read(persistenceServiceProvider);
  // Split the stored http://host:port back into its parts for editing.
  final current = Uri.tryParse(persistence.getServerUrl());
  final hostText = (current?.host.isNotEmpty ?? false)
      ? current!.host
      : kDefaultPbHost;
  final portText = (current?.hasPort ?? false)
      ? '${current!.port}'
      : kDefaultPbPort;

  final typed = await showFieldsSheet(
    context,
    title: context.l10n.intServerTitle,
    confirmLabel: context.l10n.commonSave,
    fields: [
      SheetField(
        label: context.l10n.setPbHost,
        initial: hostText,
        hint: kDefaultPbHost,
        // Plain text, not number: a Tailscale hostname is as valid here as a
        // LAN address.
      ),
      SheetField(
        label: context.l10n.setPbPort,
        initial: portText,
        hint: kDefaultPbPort,
        keyboardType: TextInputType.number,
      ),
    ],
  );

  if (typed == null) return false;

  final host = typed[0].isEmpty ? kDefaultPbHost : typed[0];
  final port = typed[1].isEmpty ? kDefaultPbPort : typed[1];
  final url = 'http://$host:$port';
  await persistence.setServerUrl(url);
  ref.read(pocketbaseInstanceProvider).baseURL = url;
  return true;
}
