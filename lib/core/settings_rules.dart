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
