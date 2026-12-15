import 'package:budgetti/core/services/pocketbase_sync_service.dart'
    show SyncSummary;
import 'package:budgetti/core/settings_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the settings screens decide: how Preferenze reads the notifications
/// (the lamp is for a phone that blocks what the owner asked for), and the
/// letter on the avatar when there is no picture, and the picture of an account.
void main() {
  group('notificationsReading: the display of Preferenze', () {
    test('asked for and blocked by the phone: the lamp state', () {
      expect(
        notificationsReading(enabled: true, blocked: true),
        NotificationsReading.blocked,
      );
    });

    test(
      'a refusal at the prompt blocks even while the switch is still off',
      () {
        expect(
          notificationsReading(enabled: false, blocked: true),
          NotificationsReading.blocked,
        );
      },
    );

    test('allowed: on, no lamp', () {
      expect(
        notificationsReading(enabled: true, blocked: false),
        NotificationsReading.on,
      );
    });

    test('switched off by the owner is calm: off, not blocked', () {
      expect(
        notificationsReading(enabled: false, blocked: false),
        NotificationsReading.off,
      );
    });

  });

  group('permissionBlocked: what the phone said, kept until it changes', () {
    test('asked for and not given: blocked', () {
      expect(
        permissionBlocked(granted: false, enabled: true, flagged: false),
        isTrue,
      );
    });

    test('given: never blocked, whatever was flagged before', () {
      for (final enabled in [true, false]) {
        for (final flagged in [true, false]) {
          expect(
            permissionBlocked(
              granted: true,
              enabled: enabled,
              flagged: flagged,
            ),
            isFalse,
            reason: 'enabled $enabled, flagged $flagged',
          );
        }
      }
    });

    test('not asked for (the owner switched them off): nothing to block', () {
      expect(
        permissionBlocked(granted: false, enabled: false, flagged: false),
        isFalse,
      );
    });

    test('a refused prompt leaves the switch off but stays blocked', () {
      expect(
        permissionBlocked(granted: false, enabled: false, flagged: true),
        isTrue,
      );
    });
  });

  group('avatarInitial: the letter on the disc', () {
    test('the first letter, in capitals', () {
      expect(avatarInitial('marta'), 'M');
      expect(avatarInitial('Marta Rossi'), 'M');
    });

    test('spaces before the name do not count', () {
      expect(avatarInitial('  luca'), 'L');
    });

    test('an accented or non-latin first letter is kept whole', () {
      expect(avatarInitial('élodie'), 'É');
      expect(avatarInitial('😀 fan'), '😀');
    });

    test('no name gives a question mark, never an empty disc', () {
      expect(avatarInitial(''), '?');
      expect(avatarInitial('   '), '?');
    });
  });

  group('accountKind: the picture on an account row', () {
    test('the money in the pocket', () {
      expect(accountKind('Contanti'), AccountKind.cash);
      expect(accountKind('Cash'), AccountKind.cash);
    });

    test('an online wallet', () {
      expect(accountKind('PayPal'), AccountKind.web);
    });

    test('a card account', () {
      expect(accountKind('Revolut'), AccountKind.card);
      expect(accountKind('Carta prepagata'), AccountKind.card);
    });

    test('capitals and edge spaces do not matter', () {
      expect(accountKind('  PAYPAL '), AccountKind.web);
    });

    test('anything else is a bank', () {
      expect(accountKind('Widiba'), AccountKind.bank);
      expect(accountKind(''), AccountKind.bank);
    });
  });

  group('captureAccess: what the Banca notice says', () {
    test('a capture that is on and allowed is calm', () {
      expect(captureAccess(wanted: true, granted: true), CaptureAccess.granted);
    });

    test('wanted and refused is the one trouble (the lamp)', () {
      expect(captureAccess(wanted: true, granted: false), CaptureAccess.missing);
    });

    test('nothing wanted is nothing wrong, with or without the access', () {
      expect(captureAccess(wanted: false, granted: false), CaptureAccess.idle);
      expect(captureAccess(wanted: false, granted: true), CaptureAccess.idle);
    });
  });

  group('backupState: the display of the Backup tab', () {
    test('never ran, nothing failed', () {
      expect(backupState(lastMillis: 0, error: null), BackupState.never);
    });

    test('ran without a word of trouble', () {
      expect(backupState(lastMillis: 1, error: null), BackupState.ok);
    });

    test('an error is said even after a good run', () {
      expect(backupState(lastMillis: 1, error: 'disk full'), BackupState.failed);
      expect(backupState(lastMillis: 0, error: 'disk full'), BackupState.failed);
    });
  });

  group('syncOutcome: what the sync stored about its last run', () {
    test('every outcome reads back from the code it was stored as', () {
      // Literals: they are what is on the phone, so a renamed case must fail.
      expect(syncOutcome('inSync'), SyncOutcome.inSync);
      expect(syncOutcome('changed'), SyncOutcome.changed);
      expect(syncOutcome('failed'), SyncOutcome.failed);
      expect(syncOutcome('expired'), SyncOutcome.expired);
    });

    test('nothing stored, or a code from a newer build, is never', () {
      expect(syncOutcome(null), SyncOutcome.never);
      expect(syncOutcome('something-else'), SyncOutcome.never);
    });
  });

  group('SyncSummary.outcome: how a run ended, for the Cloud display', () {
    test('nothing to move is in step', () {
      expect(const SyncSummary().outcome, SyncOutcome.inSync);
    });

    test('rows moved is a change; a skipped row alone is too', () {
      expect(const SyncSummary(pushed: 2).outcome, SyncOutcome.changed);
      expect(const SyncSummary(skipped: 1).outcome, SyncOutcome.changed);
    });

    test('an expired session and an error win over the counts', () {
      expect(
        const SyncSummary(authExpired: true, pushed: 2).outcome,
        SyncOutcome.expired,
      );
      expect(
        const SyncSummary(error: 'boom', pulled: 1).outcome,
        SyncOutcome.failed,
      );
    });
  });
}
