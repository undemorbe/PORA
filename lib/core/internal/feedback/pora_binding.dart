import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';

/// Binding приложения: звуки и вибрация самого Flutter (щелчок кнопок на
/// Android, долгое нажатие, выделение текста) подчиняются [AppFeedback].
class PoraBinding extends WidgetsFlutterBinding {
  static PoraBinding? _instance;

  static WidgetsBinding ensureInitialized() => _instance ??= PoraBinding();

  @override
  BinaryMessenger createBinaryMessenger() => FeedbackGateMessenger(
    super.createBinaryMessenger(),
    hapticsEnabled: () => AppFeedback.instance.hapticsEnabled,
  );
}

/// Не пропускает на платформу системный щелчок (у приложения свои звуки) и,
/// если вибрация выключена, запросы вибрации.
class FeedbackGateMessenger extends BinaryMessenger {
  const FeedbackGateMessenger(this._inner, {required this.hapticsEnabled});

  final BinaryMessenger _inner;
  final bool Function() hapticsEnabled;

  bool _isBlocked(ByteData message) =>
      switch (SystemChannels.platform.codec.decodeMethodCall(message).method) {
        'SystemSound.play' => true,
        'HapticFeedback.vibrate' => !hapticsEnabled(),
        _ => false,
      };

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    if (channel == SystemChannels.platform.name &&
        message != null &&
        _isBlocked(message)) {
      return Future.value(
        SystemChannels.platform.codec.encodeSuccessEnvelope(null),
      );
    }
    return _inner.send(channel, message);
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) =>
      _inner.setMessageHandler(channel, handler);

  @override
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? data,
    ui.PlatformMessageResponseCallback? callback,
  ) async =>
      ui.channelBuffers.push(channel, data, (reply) => callback?.call(reply));
}
