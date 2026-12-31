import 'dart:async';
import 'dart:io';

import 'package:pora/core/internal/errors/failure.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mobx/mobx.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/analytics/backend/backend_event_sink.dart';
import 'package:pora/core/internal/analytics/usage/usage_tracker.dart';
import 'package:pora/core/features/settings/domain/entity/feedback_kind.dart';
import 'package:pora/core/features/settings/domain/entity/message_entity.dart';
import 'package:pora/core/features/settings/domain/usecase/send_support_msg.dart';
import 'package:pora/core/features/user/domain/entity/user/user_entity.dart';
import 'package:pora/core/internal/cache/hive_json_cache.dart';
import 'package:pora/core/internal/di/export.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';
import 'package:pora/core/internal/platform/home_widget_service.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';
import 'package:pora/core/internal/offline/outbox.dart';
part 'settings_store.g.dart';

/// Сколько logout ждёт отправки аналитики: зависший запрос (Dio-таймауты по
/// 30 с) не должен держать пользователя на экране настроек.
@visibleForTesting
Duration logoutAnalyticsFlushTimeout = const Duration(seconds: 5);

class SettingsStore = _SettingsStoreBase with _$SettingsStore;

abstract class _SettingsStoreBase with Store {
  @observable
  UserEntity? user;

  @computed
  String? get profileImageUrl => user?.imageUrl;

  @observable
  File? profileImageFile;

  @observable
  bool? isLoadingImage;

  @action
  Future<void> setProfileImage() async {
    final imagePicker = GetIt.I<ImagePicker>();
    final XFile? pickedFile = await imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) return;
    try {
      isLoadingImage = true;

      // Run the pipeline
      final File? processedImage =
          await ImageProcessingService.RepublicImageProcess(
            File(pickedFile.path),
          );

      if (processedImage != null) {
        profileImageFile = processedImage;
        await GetIt.I<UpdateUserUseCase>()
            .call(image: File(processedImage.path))
            .whenComplete(() => getUserMe());
        isLoadingImage = false;
      }
    } catch (e) {
      Logger.talker.error("Error processing image: $e");
    } finally {
      isLoadingImage = false;
    }
  }

  @action
  Future<void> getUserMe() async {
    final user = await GetIt.I<GetUserUseCase>().call();
    if (user.isRight) {
      this.user = user.right;
    }
  }

  /// Выходит из аккаунта. С [keepQuickSignIn] сессия на сервере остаётся и
  /// ждёт быстрого входа; если он выключен, выход всё равно полный.
  @action
  Future<void> logout({bool keepQuickSignIn = false}) async {
    // Пока токен жив (до серверного logout) — отправляем накопленные события
    // текущего юзера. Не дождались — остаток вычистит _clearSession.
    await BackendEventSink.instance.flush().timeout(
      logoutAnalyticsFlushTimeout,
      onTimeout: () {},
    );
    final quickSignIn = GetIt.I<QuickSignIn>();
    if (!keepQuickSignIn || !await quickSignIn.keepSession()) {
      await quickSignIn.forget();
      await GetIt.I<LogoutUseCase>().call();
    }
    await _clearSession();
  }

  @observable
  bool isDeletingAccount = false;

  /// Безвозвратно удаляет аккаунт. Возвращает `false` при ошибке сервера —
  /// локальная сессия тогда остаётся, UI покажет snackbar.
  /// Аналитику удалённого аккаунта не досылаем — только чистим очередь.
  @action
  Future<bool> deleteAccount() async {
    failure = null;
    isDeletingAccount = true;
    try {
      final res = await GetIt.I<DeleteAccountUseCase>().call();
      if (res.isLeft) {
        failure = res.left;
        return false;
      }
      await GetIt.I<QuickSignIn>().forget();
      await _clearSession();
      return true;
    } finally {
      isDeletingAccount = false;
    }
  }

  Future<void> _clearSession() async {
    // Неотправленные операции принадлежат ушедшему юзеру — с токеном
    // следующего их проигрывать нельзя. Чистим до токенов, чтобы flush
    // не успел проиграть их без авторизации.
    await GetIt.I<Outbox>().clear();
    // События ушедшего юзера не смешиваем с событиями следующего; чистим до
    // токенов — фоновый flush не успеет отправить их с чужой авторизацией.
    await BackendEventSink.instance.clear();
    final tokensStore = GetIt.I<TokensSecureStore>();
    await tokensStore.clearTokens();
    // Чистим весь offline-cache — новый юзер не должен видеть чужие снапшоты.
    await HiveJsonCache.clear();
    if (GetIt.I.isRegistered<ItemSetsStore>()) GetIt.I<ItemSetsStore>().reset();
    if (GetIt.I.isRegistered<FriendsStore>()) GetIt.I<FriendsStore>().reset();
    // Советы составлены по спискам и аллергенам ушедшего юзера.
    if (GetIt.I.isRegistered<TipQueue>()) GetIt.I<TipQueue>().clear();
    await UsageTracker.instance.clear();
    await GetIt.I<LastListPrefs>().clear();
    GetIt.I<AuthState>().setUnauthenticated();
    // После смены статуса: поздняя загрузка групп виджет уже не заполнит.
    await HomeWidgetService.instance.clear();
    await PendingBoughtQueue.instance.clear();
    await ShoppingTripService.instance.end();
  }

  /// Почему не вышло последнее действие.
  Failure? failure;

  @observable
  bool isSendingSupport = false;

  /// Отправляет сообщение в поддержку. Возвращает `true` при успехе,
  /// `false` — пустой текст или ошибка отправки (UI покажет snackbar).
  @action
  Future<bool> sendSupportMessage({
    required String text,
    FeedbackKind kind = FeedbackKind.other,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    failure = null;
    isSendingSupport = true;
    try {
      final res = await GetIt.I<SendSupportMsgUseCase>().call(
        message: MessageEntity(title: kind.emailTitle, message: trimmed),
      );
      if (res.isRight) {
        unawaited(AnalyticsService.instance.logSupportMessageSent());
      }
      if (res.isLeft) failure = res.left;
      return res.isRight;
    } finally {
      isSendingSupport = false;
    }
  }
}
