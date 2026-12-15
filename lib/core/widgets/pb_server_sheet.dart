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
  final (hostText, portText) = pbHostPort(persistence.getServerUrl());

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
  await savePbServer(ref, typed[0], typed[1]);
  return true;
}

/// The stored `http://host:port` split back into its parts for editing, the
/// defaults where nothing is stored.
(String host, String port) pbHostPort(String url) {
  final current = Uri.tryParse(url);
  return (
    (current?.host.isNotEmpty ?? false) ? current!.host : kDefaultPbHost,
    (current?.hasPort ?? false) ? '${current!.port}' : kDefaultPbPort,
  );
}

/// Stores `http://host:port` (an empty part falls back to the default) and
/// retargets the live client.
Future<void> savePbServer(WidgetRef ref, String host, String port) async {
  final url =
      'http://${host.isEmpty ? kDefaultPbHost : host}:'
      '${port.isEmpty ? kDefaultPbPort : port}';
  await ref.read(persistenceServiceProvider).setServerUrl(url);
  ref.read(pocketbaseInstanceProvider).baseURL = url;
}
