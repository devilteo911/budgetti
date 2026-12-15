// What the settings screens decide, pure (`test/settings_rules_test.dart`): the
// widgets draw.

/// How Preferenze reads the notifications.
enum NotificationsReading {
  /// The owner wants them and the phone does not let them through: the lamp,
  /// and the key to the system settings.
  blocked,
  on,

  /// The owner's own switch is off: nothing is wrong.
  off,
}

/// [blocked] is what the system said (the permission check, or a refusal at the
/// prompt): it wins over the switch, a refused prompt having left the switch off.
NotificationsReading notificationsReading({
  required bool enabled,
  required bool blocked,
}) {
  if (blocked) return NotificationsReading.blocked;
  return enabled ? NotificationsReading.on : NotificationsReading.off;
}

/// Whether the phone is blocking notifications, from what it just said
/// ([granted]), whether the owner wants them ([enabled]) and whether a refused
/// prompt already flagged it ([flagged]): the prompt leaves the switch off, so the
/// flag keeps the lamp lit until the phone lets them through, not until the owner
/// flips a switch. Given, it is never blocked; not wanted and not flagged, there
/// is nothing to block.
bool permissionBlocked({
  required bool granted,
  required bool enabled,
  required bool flagged,
}) => !granted && (enabled || flagged);

/// The letter on the disc of an owner with no picture: the first character of
/// the name (a whole emoji, not half a surrogate pair), in capitals; '?' for
/// no name.
// ponytail: a code point, not a grapheme cluster: a letter written as a base plus
// a combining mark (rare in typed names) keeps only the base.
String avatarInitial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return String.fromCharCode(trimmed.runes.first).toUpperCase();
}

/// What an account row draws on its disc.
enum AccountKind { bank, card, web, cash }

/// The picture of an account, read from its name.
// ponytail: a few names the owner uses (the board draws four pictures); an
// account has no type of its own, so anything unknown is a bank.
AccountKind accountKind(String name) {
  final n = name.trim().toLowerCase();
  if (n.contains('contant') || n.contains('cash')) return AccountKind.cash;
  if (n.contains('paypal')) return AccountKind.web;
  if (n.contains('revolut') || n.contains('carta') || n.contains('card')) {
    return AccountKind.card;
  }
  return AccountKind.bank;
}

/// What the Banca tab's notice says about the phone's access to notifications.
enum CaptureAccess {
  /// The owner switched a capture on and the phone does not let it read: the
  /// lamp, and the key to the system settings.
  missing,

  /// A capture is on and working.
  granted,

  /// No capture is switched on, whatever the phone allows: nothing to be wrong,
  /// nothing to promise.
  idle,
}

CaptureAccess captureAccess({required bool wanted, required bool granted}) =>
    !wanted
    ? CaptureAccess.idle
    : granted
    ? CaptureAccess.granted
    : CaptureAccess.missing;

/// How the Backup tab's display reads the automatic backup.
enum BackupState {
  never,
  ok,

  /// The last run left an error: it is said, even after a good run before it.
  failed,
}

BackupState backupState({required int lastMillis, required String? error}) =>
    error != null
    ? BackupState.failed
    : lastMillis == 0
    ? BackupState.never
    : BackupState.ok;

/// How the last PocketBase sync ended, as the sync stored it (`outcome` of its
/// summary, by [name]).
enum SyncOutcome { never, inSync, changed, failed, expired }

SyncOutcome syncOutcome(String? stored) => SyncOutcome.values.firstWhere(
  (o) => o.name == stored,
  orElse: () => SyncOutcome.never,
);
