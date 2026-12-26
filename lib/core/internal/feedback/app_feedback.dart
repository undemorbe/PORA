import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/feedback/feedback_prefs.dart';
import 'package:pora/core/internal/feedback/sound_player.dart';

/// Звук и вибрация в ответ на действия. Обычные нажатия ловит `TapFeedback`,
/// экраны зовут [play] только для событий со своим звуком.
class AppFeedback {
  @visibleForTesting
  AppFeedback({this._player = const NativeSoundPlayer()});

  static final AppFeedback instance = AppFeedback();

  final SoundPlayer _player;
  FeedbackPrefs? _prefs;
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _tapPending = false;

  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;

  Future<void> attach(FeedbackPrefs prefs) async {
    _prefs = prefs;
    _soundEnabled = await prefs.isSoundEnabled();
    _hapticsEnabled = await prefs.isHapticsEnabled();
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    await _prefs?.setSoundEnabled(value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    _hapticsEnabled = value;
    await _prefs?.setHapticsEnabled(value);
  }

  void play(FeedbackCue cue) {
    _tapPending = false;
    if (_soundEnabled) _player.play(cue);
    if (_hapticsEnabled) unawaited(_vibrate(cue));
  }

  /// Нажатие. Ждёт обработчик кнопки: если тот сыграл свой звук, щелчок
  /// поверх него не нужен.
  void tap() {
    if (_tapPending) return;
    _tapPending = true;
    scheduleMicrotask(() {
      if (_tapPending) play(FeedbackCue.tap);
    });
  }

  static Future<void> _vibrate(FeedbackCue cue) => switch (cue) {
    FeedbackCue.tap || FeedbackCue.uncheck => HapticFeedback.selectionClick(),
    FeedbackCue.check ||
    FeedbackCue.add ||
    FeedbackCue.remove ||
    FeedbackCue.success => HapticFeedback.lightImpact(),
    FeedbackCue.failure => HapticFeedback.mediumImpact(),
  };
}
