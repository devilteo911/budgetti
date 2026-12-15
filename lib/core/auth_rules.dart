/// The rules of the sign-in and of the first sync choice (`Accesso.png`), away
/// from the widgets. Pure: no clock, no I/O.
library;

/// Both fields filled: the key of the sign-in lights only then.
bool canSignIn(String email, String password) =>
    email.trim().isNotEmpty && password.isNotEmpty;

/// The name the home greets with: three letters at least, edge spaces aside.
const kUsernameMinLength = 3;
bool usernameOk(String name) => name.trim().length >= kUsernameMinLength;

/// The stored `http://host:port` as the head names it: the host alone.
String serverHost(String url) => Uri.tryParse(url)?.host ?? '';

/// The same with its port when it has one: what the screen says once the
/// server does not answer.
String serverAddress(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return '';
  return uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;
}

/// The two ways the first sync can go (restoring a file and leaving it for later
/// are not a question of counts).
enum SyncPath { download, upload }

/// What the display says under the two counts.
enum SyncCaption { phoneEmpty, serverEmpty, both, none }

class SyncChoice {
  const SyncChoice({
    required this.canDownload,
    required this.canUpload,
    required this.advised,
    required this.caption,
  });

  final bool canDownload;
  final bool canUpload;

  /// The one that is plainly right (amber), or null when both sides hold
  /// something and only the owner knows which is the truth.
  final SyncPath? advised;
  final SyncCaption caption;
}

/// [serverRows] is everything the server holds for the owner (accounts and
/// categories count: a server with them is worth downloading); [deviceTransactions]
/// the phone's movements (a fresh install is seeded with default accounts and
/// categories, which are not worth uploading).
// ponytail: a phone with accounts and budgets but no movement reads as empty and
// cannot be uploaded from here; Integrazioni › Invia tutto still can.
SyncChoice syncChoice({
  required int serverRows,
  required int deviceTransactions,
}) {
  final server = serverRows > 0;
  final device = deviceTransactions > 0;
  return SyncChoice(
    canDownload: server,
    canUpload: device,
    advised: server && !device
        ? SyncPath.download
        : device && !server
        ? SyncPath.upload
        : null,
    caption: switch ((server, device)) {
      (true, false) => SyncCaption.phoneEmpty,
      (false, true) => SyncCaption.serverEmpty,
      (true, true) => SyncCaption.both,
      (false, false) => SyncCaption.none,
    },
  );
}

/// What has come of the download: [shown] never reads past [total] (the server's
/// count leaves the deleted rows out, the download does not) and [lit] is how
/// many of [ticks] that lights.
({int shown, int lit}) downloadReading({
  required int fetched,
  required int total,
  required int ticks,
}) {
  if (total <= 0) return (shown: 0, lit: 0);
  final shown = fetched.clamp(0, total);
  return (shown: shown, lit: shown * ticks ~/ total);
}
