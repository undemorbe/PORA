import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/feedback/feedback_prefs.dart';
import 'package:pora/core/internal/feedback/pora_binding.dart';

import '../helpers/fake_local_db.dart';
import '../helpers/fake_sound_player.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late FakeSoundPlayer player;
  late AppFeedback feedback;
  late List<String> platformCalls;

  setUp(() {
    player = FakeSoundPlayer();
    feedback = AppFeedback(player: player);
    platformCalls = [];
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCalls.add(call.method);
      return null;
    });
  });

  tearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );

  test('every cue has a sound file', () {
    for (final cue in FeedbackCue.values) {
      expect(File(cue.asset).existsSync(), isTrue, reason: cue.asset);
    }
  });

  test('plays sound and vibrates by default', () {
    feedback.play(FeedbackCue.add);
    expect(player.played, [FeedbackCue.add]);
    expect(platformCalls, ['HapticFeedback.vibrate']);
  });

  test('sound and vibration are switched off independently', () async {
    await feedback.setSoundEnabled(false);
    feedback.play(FeedbackCue.add);
    expect(player.played, isEmpty);
    expect(platformCalls, hasLength(1));

    await feedback.setSoundEnabled(true);
    await feedback.setHapticsEnabled(false);
    feedback.play(FeedbackCue.add);
    expect(player.played, [FeedbackCue.add]);
    expect(platformCalls, hasLength(1));
  });

  test('settings survive a restart', () async {
    final db = FakeLocalDB();
    await feedback.attach(FeedbackPrefs(db));
    expect(feedback.soundEnabled, isTrue);
    expect(feedback.hapticsEnabled, isTrue);
    await feedback.setSoundEnabled(false);
    await feedback.setHapticsEnabled(false);

    final restarted = AppFeedback(player: player);
    await restarted.attach(FeedbackPrefs(db));
    expect(restarted.soundEnabled, isFalse);
    expect(restarted.hapticsEnabled, isFalse);
  });

  test('own cue of a button replaces the generic tap', () async {
    feedback
      ..tap()
      ..play(FeedbackCue.check);
    await pumpEventQueue();
    expect(player.played, [FeedbackCue.check]);

    feedback.tap();
    await pumpEventQueue();
    expect(player.played, [FeedbackCue.check, FeedbackCue.tap]);
  });

  group('FeedbackGateMessenger', () {
    Future<void> send(bool haptics, String method) => OptionalMethodChannel(
      SystemChannels.platform.name,
      SystemChannels.platform.codec,
      FeedbackGateMessenger(messenger, hapticsEnabled: () => haptics),
    ).invokeMethod<void>(method);

    test('drops the system click', () async {
      await send(true, 'SystemSound.play');
      expect(platformCalls, isEmpty);
    });

    test('drops framework vibration only when it is off', () async {
      await send(false, 'HapticFeedback.vibrate');
      expect(platformCalls, isEmpty);
      await send(true, 'HapticFeedback.vibrate');
      expect(platformCalls, ['HapticFeedback.vibrate']);
    });

    test('passes everything else', () async {
      await send(false, 'Clipboard.setData');
      expect(platformCalls, ['Clipboard.setData']);
    });
  });
}
