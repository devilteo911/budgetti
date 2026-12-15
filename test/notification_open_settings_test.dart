import 'package:budgetti/core/services/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The key of the blocked-notifications notice reaches the app's own page in the
/// system settings through the one channel the bank listener already uses.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('budgetti/notifications');
  final calls = <String>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          return null;
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('on Android it asks the activity to open the notification page', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    await NotificationService().openSystemSettings();

    // not `openSettings`: that one opens the listener access of the bank capture
    expect(calls, ['openAppNotificationSettings']);
  });

  test('elsewhere there is nothing to open', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    await NotificationService().openSystemSettings();

    expect(calls, isEmpty);
  });
}
