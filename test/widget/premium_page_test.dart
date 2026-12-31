import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pora/core/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';
import 'package:pora/core/features/subscription/presentation/screen/premium_screen.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';
import 'package:pora/core/internal/theme/themes_colors/app_themes.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';

import '../helpers/fake_subscription.dart';

void main() {
  late FakeSubscriptionRepository repo;
  late FakeBilling billing;

  setUp(() {
    repo = FakeSubscriptionRepository();
    billing = FakeBilling();
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view.physicalSize = const Size(400, 1600);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  tearDown(() => GetIt.I.reset());

  Future<void> open(
    WidgetTester tester, {
    bool android = true,
    PremiumFeature? feature,
  }) async {
    GetIt.I.registerSingleton<SubscriptionStore>(
      SubscriptionStore(repository: repo, billing: android ? billing : null)
        ..start(AuthState()..setAuthenticated()),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: PoraTheme.light,
        locale: const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: PremiumPage(source: 'settings', feature: feature),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows plans, terms and buys the selected one', (tester) async {
    await open(tester);

    expect(find.text('Использовано бесплатных списков: 2 из 5'), findsOne);
    expect(find.text('Меню на неделю'), findsOne);
    expect(find.textContaining('Без подписки остаются'), findsOne);
    expect(find.text('Как устроена подписка'), findsOne);
    expect(find.text('Отмена в любой момент'), findsOne);
    expect(find.text('1990 ₽ / год'), findsOne);
    expect(find.text('Пробный период: 7 дней'), findsOne);
    expect(find.textContaining('затем 1990 ₽ / год'), findsOne);
    expect(find.text('Попробовать бесплатно'), findsOne);

    await tester.tap(find.text('299 ₽ / месяц'));
    await tester.pump();
    expect(
      find.textContaining('299 ₽ / месяц. Подписка продлевается'),
      findsOne,
    );
    await tester.tap(find.text('Оформить подписку'));
    await tester.pump();
    expect(billing.bought, hasLength(1));

    billing.stream.add([purchase(PurchaseStatus.purchased)]);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Premium подключён'), findsOne);
    expect(find.textContaining('Продлится 15 января 2027'), findsOne);
    expect(find.text('Управлять в Google Play'), findsOne);
  });

  testWidgets('three plans with names and AI allowance', (tester) async {
    billing.products = tierProducts();
    repo.plansResult = Right(tierDetails);
    await open(tester);

    for (final name in ['Solo', 'Plus', 'Family']) {
      expect(find.text(name), findsOne);
    }
    expect(find.text('Около 900 запросов к AI в месяц'), findsOne);
    expect(
      find.text('Premium для семьи: до 6 человек, лимит AI общий'),
      findsOne,
    );
    expect(
      find.textContaining('Только в тарифах: Plus, Family'),
      findsNWidgets(2),
    );
    // Plus отмечен заранее: самый дешёвый тариф, где есть всё.
    expect(find.text('Самый популярный'), findsOne);
    await tester.tap(find.text('Оформить подписку'));
    await tester.pump();
    expect(billing.bought.single.productDetails.rawPrice, 399);
  });

  testWidgets('highlights Plus as most popular with 6-day free trial', (
    tester,
  ) async {
    billing.products = tierProducts(plusTrial: 'P6D');
    repo.plansResult = Right(tierDetails);
    await open(tester);

    expect(find.text('Самый популярный'), findsOne);
    expect(find.text('Пробный период: 6 дней'), findsOne);
    expect(find.text('Попробовать бесплатно'), findsOne);
    expect(
      find.textContaining('Пробный период: 6 дней, затем 399 ₽ / месяц'),
      findsOne,
    );
  });

  testWidgets('Solo is offered a plan with the missing feature', (
    tester,
  ) async {
    billing
      ..products = tierProducts()
      ..past = [pastPurchase('old')];
    repo
      ..plansResult = Right(tierDetails)
      ..statusResult = Right(
        subscription(
          premium: true,
          plan: 'Solo',
          weekMenu: false,
          insights: false,
        ),
      );
    await open(tester, feature: PremiumFeature.weekMenu);

    expect(find.text('«Меню на неделю» не входит в ваш тариф'), findsOne);
    expect(find.text('Solo'), findsNothing);
    expect(find.text('Family'), findsOne);
    await tester.tap(find.widgetWithText(PoraPrimaryButton, 'Сменить тариф'));
    await tester.pump();
    expect(billing.bought.single.productDetails.rawPrice, 399);
  });

  testWidgets('family member sees who pays and is not offered plans', (
    tester,
  ) async {
    billing.products = tierProducts();
    repo
      ..plansResult = Right(tierDetails)
      ..statusResult = Right(
        subscription(premium: true, plan: 'Family', provider: 'family'),
      );
    await open(tester);

    expect(find.text('Premium подключён: Family'), findsOne);
    expect(find.text('Подписку оформил участник вашей семьи'), findsOne);
    expect(find.text('Сменить тариф'), findsNothing);
    expect(find.text('Управлять в Google Play'), findsNothing);
  });

  testWidgets('active plan and AI allowance left', (tester) async {
    repo.statusResult = Right(
      subscription(premium: true, plan: 'Plus', aiLeft: 62),
    );
    await open(tester);
    expect(find.text('Premium подключён: Plus'), findsOne);
    expect(find.text('Осталось лимита AI: 62%'), findsOne);
  });

  testWidgets('payment problem', (tester) async {
    repo.statusResult = Right(
      subscription(premium: true, state: 'grace_period'),
    );
    await open(tester);
    expect(find.text('Проблема с оплатой'), findsOne);
  });

  testWidgets('store without billing', (tester) async {
    await open(tester, android: false);
    expect(
      find.text('На этом устройстве оформить подписку пока нельзя'),
      findsOne,
    );
    expect(find.text('Восстановить покупки'), findsNothing);
  });

  // App Store не принимает упоминания другого магазина.
  for (final (state, visible) in [
    ('none', 'Отмена в любой момент'),
    ('active', 'Premium подключён'),
    ('grace_period', 'Проблема с оплатой'),
  ]) {
    testWidgets('iOS never mentions Google Play: $state', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        repo.statusResult = Right(
          subscription(premium: state != 'none', state: state),
        );
        await open(tester, android: false);
        expect(find.text(visible), findsOne);
        expect(find.textContaining('Google'), findsNothing);
        expect(find.textContaining('Там же, где оформляли'), findsOne);

        unawaited(
          confirmDeleteAccount(tester.element(find.byType(PremiumPage))),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Автопродление подписки'), findsOne);
        expect(find.textContaining('Google'), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }
}
