import 'dart:io';

import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/features/profile/avatar_disc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.buildTheme(brightness: Brightness.light),
  home: Scaffold(body: Center(child: child)),
);

/// The disc that stands for the owner (Impostazioni, Profilo): the picture if one
/// was chosen, else the first letter of the name; the camera mark only where the
/// picture can be changed.
void main() {
  testWidgets('with no picture, the letter of the name', (tester) async {
    await tester.pumpWidget(host(const AvatarDisc(name: 'marta')));

    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('a picture that is not there falls back to the letter', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const AvatarDisc(name: 'Marta', imagePath: '/nowhere/avatar.png')),
    );

    expect(find.text('M'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a picture that is there is shown, and the letter is not', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('avatar');
    addTearDown(() => dir.deleteSync(recursive: true));
    // a 1x1 PNG
    final file = File('${dir.path}/a.png')
      ..writeAsBytesSync([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D, //
        0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
        0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xFF, 0xFF, 0x3F,
        0x00, 0x05, 0xFE, 0x02, 0xFE, 0xA7, 0x35, 0x81, 0x84, 0x00, 0x00, 0x00,
        0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
      ]);

    await tester.pumpWidget(
      host(AvatarDisc(name: 'Marta', imagePath: file.path)),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('M'), findsNothing);
  });

  testWidgets('the camera mark is only where the picture can change', (
    tester,
  ) async {
    await tester.pumpWidget(host(const AvatarDisc(name: 'M')));
    expect(find.byIcon(Icons.photo_camera_outlined), findsNothing);

    await tester.pumpWidget(host(const AvatarDisc(name: 'M', camera: true)));
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
  });

  testWidgets('it is as big as it is asked to be', (tester) async {
    await tester.pumpWidget(host(const AvatarDisc(name: 'M', size: 52)));

    expect(tester.getSize(find.byType(AvatarDisc)), const Size(52, 52));
  });
}
