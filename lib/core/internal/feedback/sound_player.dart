import 'dart:async';

import 'package:flutter/services.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/logging/logger.dart';

abstract interface class SoundPlayer {
  void play(FeedbackCue cue);
}

/// Короткие звуки через SoundPool (Android) и System Sound Services (iOS):
/// без задержки, молчат в беззвучном режиме, не прерывают музыку.
class NativeSoundPlayer implements SoundPlayer {
  const NativeSoundPlayer();

  static const channel = MethodChannel('pora/sounds');

  @override
  void play(FeedbackCue cue) => unawaited(_play(cue));

  Future<void> _play(FeedbackCue cue) async {
    try {
      await channel.invokeMethod<void>('play', cue.asset);
    } on MissingPluginException {
      // Платформа без звуков (web, desktop, тесты).
    } on PlatformException catch (e, s) {
      Logger.talker.warning('Sound failed: ${cue.name}', e, s);
    }
  }
}
