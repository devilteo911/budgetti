import 'package:budgetti/core/auth_rules.dart';
import 'package:budgetti/core/widgets/pb_server_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

/// The sign-in and the first sync choice (`Accesso.png`): what is offered, what
/// is advised and what the screens say, decided away from the widgets.
void main() {
  group('signing in', () {
    test('needs both fields, the address without its edge spaces', () {
      expect(canSignIn('', ''), isFalse);
      expect(canSignIn('me@home.it', ''), isFalse);
      expect(canSignIn('  ', 'secret'), isFalse);
      expect(canSignIn(' me@home.it ', 'secret'), isTrue);
    });
  });

  group('the name', () {
    test('three letters at least, edge spaces aside', () {
      expect(usernameOk('Gi'), isFalse);
      expect(usernameOk('  Gi  '), isFalse);
      expect(usernameOk(' Gio '), isTrue);
    });
  });

  group('the server, as the screens name it', () {
    test('host alone in the head, host and port once it does not answer', () {
      expect(serverHost('http://192.168.1.10:8090'), '192.168.1.10');
      expect(serverAddress('http://192.168.1.10:8090'), '192.168.1.10:8090');
      expect(serverAddress('http://pb.home'), 'pb.home');
    });

    test('the sheet splits the stored address into host and port', () {
      expect(pbHostPort('http://192.168.1.10:8090'), ('192.168.1.10', '8090'));
    });

    test('nothing stored is nothing named', () {
      expect(serverHost(''), '');
      expect(serverAddress(''), '');
      expect(serverHost('not a url'), '');
    });
  });

  group('the first sync choice', () {
    test('an empty phone and a full server: download, the other is off', () {
      final c = syncChoice(serverRows: 1248, deviceTransactions: 0);
      expect(c.advised, SyncPath.download);
      expect(c.canDownload, isTrue);
      expect(c.canUpload, isFalse);
      expect(c.caption, SyncCaption.phoneEmpty);
    });

    test('a full phone and an empty server: upload, the other is off', () {
      final c = syncChoice(serverRows: 0, deviceTransactions: 312);
      expect(c.advised, SyncPath.upload);
      expect(c.canDownload, isFalse);
      expect(c.canUpload, isTrue);
      expect(c.caption, SyncCaption.serverEmpty);
    });

    test('both full: both offered, none advised (it is the owner\'s call)', () {
      final c = syncChoice(serverRows: 1248, deviceTransactions: 312);
      expect(c.advised, isNull);
      expect(c.canDownload && c.canUpload, isTrue);
      expect(c.caption, SyncCaption.both);
    });

    test('both empty: nothing to line up', () {
      final c = syncChoice(serverRows: 0, deviceTransactions: 0);
      expect(c.advised, isNull);
      expect(c.canDownload || c.canUpload, isFalse);
      expect(c.caption, SyncCaption.none);
    });

    test(
      'a server with only accounts and categories can still be downloaded',
      () {
        // the server's rows are all of them, the phone's figure is the movements
        final c = syncChoice(serverRows: 9, deviceTransactions: 0);
        expect(c.canDownload, isTrue);
        expect(c.advised, SyncPath.download);
      },
    );
  });

  group('the download, as the display reads it', () {
    test('what has come of the total, and how many ticks that lights', () {
      expect(downloadReading(fetched: 812, total: 1248, ticks: 40).shown, 812);
      expect(downloadReading(fetched: 812, total: 1248, ticks: 40).lit, 26);
      expect(downloadReading(fetched: 0, total: 1248, ticks: 40).lit, 0);
    });

    test(
      'rows the count left out (deleted ones) never read past the total',
      () {
        final r = downloadReading(fetched: 1300, total: 1248, ticks: 40);
        expect(r.shown, 1248);
        expect(r.lit, 40);
      },
    );

    test('no total yet is no progress, not a division by zero', () {
      final r = downloadReading(fetched: 50, total: 0, ticks: 40);
      expect(r.shown, 0);
      expect(r.lit, 0);
    });
  });
}
