import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:hive/hive.dart';
import 'package:mobx/mobx.dart' show ObservableList;
import 'package:pora/core/features/brief/domain/usecases/get_brief.dart';
import 'package:pora/core/features/insights/presentation/store/statistics_store.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/onboarding/presentation/widgets/coach_marks.dart';
import 'package:pora/core/features/predictions_ai/data/prefs/tip_topics_prefs.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/generate_tips.dart';
import 'package:pora/core/features/predictions_ai/presentation/screen/predictions_screen.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/tip_queue.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/tip_topics_store.dart';
import 'package:pora/core/features/lists/domain/list_entry.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';
import 'package:pora/core/features/lists/data/prefs/last_list_prefs.dart';
import 'package:pora/core/features/invitation/presentation/screen/connection_to_other/household_connection_screen.dart';
import 'package:pora/core/features/user/presentation/screens/user_create_profile_screen.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/password_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/auth_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/password_auth_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/password_settings_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/auth_otp_confirm.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/social_auth_screen.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/list_action.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/user_lists.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/list_actions_card.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/pora_chat_widgets.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/soon_products.dart';
import 'package:pora/core/features/week_menu/domain/generate_week_menu.dart';
import 'package:pora/core/features/week_menu/domain/week_menu.dart';
import 'package:pora/core/features/week_menu/presentation/screen/week_menu_screen.dart';
import 'package:pora/core/features/week_menu/presentation/store/week_menu_store.dart';
import 'package:pora/core/features/insights/domain/entity/popular_product.dart';
import 'package:pora/core/features/families/data/models/member_model.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/presentation/screen/groups_screen.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/groups/presentation/widgets/create_group_sheet.dart';
import 'package:pora/core/features/item_detail/data/datasource/local_prefs.dart';
import 'package:pora/core/features/onboarding/data/prefs/hint_tour_prefs.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/item_detail/presentation/screen/item_detail_screen.dart';
import 'package:pora/core/features/shell/data/exit_confirm_prefs.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/features/lists/presentation/screen/concrete_list_screen.dart';
import 'package:pora/core/features/lists/presentation/screen/shop_mode_screen.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';
import 'package:pora/core/features/lists/presentation/widgets/product_tile.dart';
import 'package:pora/core/features/lists/presentation/widgets/quick_add_bar.dart';
import 'package:pora/core/features/notifications/presentation/store/notifications_store.dart';
import 'package:pora/core/features/settings/presentation/screen/settings_screen.dart';
import 'package:pora/core/features/subscription/presentation/screen/premium_screen.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/features/user/domain/entity/user/user_entity.dart';
import 'package:pora/core/features/user/domain/repository/user/user_repository.dart';
import 'package:pora/core/features/user/domain/usecase/user/get_user.dart';
import 'package:pora/core/internal/device/keep_screen_on.dart';
import 'package:pora/core/internal/widgets/winter/winter_season.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/localization/store/localization_store.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_store.dart';
import 'package:pora/core/internal/offline/outbox.dart';
import 'package:pora/core/internal/offline/outbox_replayer.dart';
import 'package:pora/core/internal/theme/store/theme_store.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/features/recipe/presentation/screen/recipe_import_screen.dart';
import 'package:pora/core/features/insights/presentation/widgets/insights_entry_card.dart';
import 'package:pora/core/features/invitation/data/models/link_code_model.dart';
import 'package:pora/core/features/invitation/domain/entity/link_code.dart';
import 'package:pora/core/features/invitation/domain/repository/invitations_repository.dart';
import 'package:pora/core/features/invitation/domain/usecase/get_invite_code.dart';
import 'package:pora/core/features/invitation/presentation/screen/household_screen.dart';

import '../helpers/fake_ai.dart';
import '../helpers/fake_friends.dart';
import '../helpers/fake_local_db.dart';
import '../helpers/fake_password_auth.dart';
import '../helpers/fake_social_auth.dart';
import '../helpers/fake_quick_sign_in.dart';
import '../helpers/fake_repositories.dart';
import '../helpers/fake_subscription.dart';
import '../helpers/fake_tokens.dart';
import '../helpers/pora_harness.dart';

MemberModel _member(String id) => MemberModel(
  id: id,
  name: id,
  joinedAt: '2026-01-01',
  colorCode: '0xFF64B5F6',
);

class _Groups extends GroupsStore {
  _Groups(List<GroupEntity> data) {
    groups.addAll(data);
    currentUserId = 'u-1';
  }

  final created = <String>[];
  final renamed = <(String, String)>[];
  Failure? renameFailure;

  @override
  Future<Failure?> renameList(String lid, String name) async {
    if (renameFailure != null) return renameFailure;
    renamed.add((lid, name));
    final i = groups.indexWhere((g) => g.list.id == lid);
    groups[i] = GroupEntity(
      list: ListModel(id: lid, name: name, sections: const []),
      familyId: groups[i].familyId,
      members: groups[i].members,
    );
    return null;
  }

  @override
  Future<void> load() async {}

  @override
  Future<String?> createGroup({
    required String name,
    required bool shared,
  }) async {
    created.add(name);
    return 'l-new';
  }
}

class _Users implements UserRepository {
  @override
  Future<Either<Failure, UserEntity>> getUser() async => Right(
    const UserEntity(id: 'u-1', name: 'Аня', email: 'anya@example.com'),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Invitations implements InvitationsRepository {
  @override
  Future<Either<Failure, LinkCodeEntity>> getInviteCode({
    required String familyId,
  }) async => Right(
    const LinkCodeModel(
      linkCode: 'aB3dE5fG7hJ9',
      linkUrl: 'https://example.com/invite/aB3dE5fG7hJ9',
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Главные экраны на телефоне 320×640: без переполнений с обычным и крупным
/// шрифтом, в обеих темах. `PORA_SHOTS=каталог` сохраняет их в PNG.
void main() {
  late Directory tmp;
  late FakeShop shop;
  late FakeSubscriptionRepository premium;

  setUpAll(() async {
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    await loadPoraFonts();
  });

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('pora_screens');
    Hive.init(tmp.path);
    shop = FakeShop([
      itemJson('1', 'Молоко', quantity: 2, unit: 'л'),
      itemJson('2', 'Хлеб бородинский нарезанный', urgent: true),
      itemJson('3', 'Яйца', quantity: 10),
      itemJson('4', 'Бананы', quantity: 1, unit: 'кг'),
      itemJson('5', 'Сыр', quantity: 300, unit: 'г'),
      itemJson('6', 'Томатный сок'),
      itemJson('7', 'Лампочка'),
      itemJson('8', 'Кофе', checked: true),
      itemJson('9', 'Помидоры', checked: true),
    ]);
    registerShop(shop);
    GroupEntity group(
      String id,
      String name,
      List<String> items, {
      String? f,
    }) => GroupEntity(
      familyId: f,
      ownerId: 'u-1',
      members: f == null ? const [] : [_member('u-1'), _member('u-2')],
      list: ListModel.fromJson(
        listJson(
          [for (final i in items) itemJson('$id-$i', i)],
          id: id,
          name: name,
        ),
      ),
    );
    premium = FakeSubscriptionRepository()..plansResult = Right(tierDetails);
    FakeSocialAuth(
      available: SocialProvider.values,
      linked: const [SocialProvider.telegram],
    ).register();
    GetIt.I
      ..registerSingleton(
        SubscriptionStore(
          repository: premium,
          billing: FakeBilling()..products = tierProducts(),
        ),
      )
      ..registerSingleton<GroupsStore>(
        _Groups([
          group('l-1', 'Продукты', [
            'Молоко',
            'Хлеб',
            'Яйца',
            'Бананы',
          ], f: 'f'),
          group('l-2', 'Дача', ['Картошка', 'Вода']),
          group('l-3', 'Очень длинное название списка', ['Мыло']),
          group('l-4', 'Аптека', []),
        ]),
      )
      ..registerSingleton(FriendsStore(remote: FakeFriends()))
      ..registerSingleton<ConnectivityStore>(ConnectivityStore())
      ..registerSingleton<OutboxReplayer>(OutboxReplayer(outbox: Outbox()))
      ..registerSingleton<NotificationsStore>(NotificationsStore())
      ..registerSingleton<ThemeStore>(ThemeStore())
      ..registerSingleton<LocalizationStore>(LocalizationStore())
      ..registerSingleton(ItemDetailsPrefs(db: FakeLocalDB()))
      ..registerSingleton(ExitConfirmPrefs(FakeLocalDB()))
      ..registerSingleton(LastListPrefs(FakeLocalDB()))
      ..registerSingleton(await _seenHints())
      ..registerFactory(() => GetUserUseCase(_Users()))
      ..registerFactory(
        () => GetInviteCodeUseCase(invitationsRepository: _Invitations()),
      )
      ..registerFactory(
        () => GetPasswordLoginUseCase(
          repository: FakePasswordAuth()..login = 'anya',
        ),
      )
      ..registerFactory(
        () => QuickSignIn(
          sessions: FakeQuickSignInRepository(enabled: true, session: 's'),
          device: FakeDeviceAuth(),
          tokens: FakeTokens(),
        ),
      )
      ..registerFactory(
        () =>
            WeekMenuStore(
                generateMenu: GenerateWeekMenuUseCase(
                  repository: FakeAi([null]),
                ),
                loadLists: fakeLoadLists(shop),
                getBrief: NoBrief(),
              )
              ..meals.addAll([
                for (final slot in weekSlots)
                  MenuMeal.parse(
                    '${slot.day}|${slot.type.name}|Паста с курицей и томатным соусом'
                    '|320|Куриное филе=120 g;Паста=80 g;Лук=0.25 pcs;Сыр=10 g',
                  )!,
              ]),
      );
  });

  tearDown(() async {
    await GetIt.I.reset();
    tmp.deleteSync(recursive: true);
  });

  Future<ListStore> loadedStore(WidgetTester tester) async {
    final store = ListStore();
    await tester.runAsync(() => store.getConcreteList(lid: 'l-1'));
    return store;
  }

  final screens = <String, Widget Function()>{
    'home': () => const GroupsPage(),
    'list': () => const ListPage(listId: 'l-1', listName: 'Продукты'),
    'item': () => const ItemDetailPage(itemId: '1'),
    'auth': () => const AuthPage(),
    'password-auth': () => const PasswordAuthPage(),
    'password-settings': () => const PasswordSettingsPage(),
    'social-telegram': () =>
        SocialAuthPage(auth: pendingSocial(SocialProvider.telegram)),
    'social-recover': () => SocialAuthPage(
      auth: pendingSocial(SocialProvider.telegram, SocialPurpose.recover),
    ),
    'social-google': () =>
        SocialAuthPage(auth: pendingSocial(SocialProvider.google)),
    'settings': () => const SettingsPage(),
    'premium': () => const PremiumPage(),
    'otp': () => OTPConfirmationPage(
      authStore: AuthStore(),
      destination: 'anya@example.com',
    ),
    'name': () => const UserCreateProfilePage(),
    'invite': () => const InvitePage(familyId: 'f'),
    'insights-entry': () =>
        Scaffold(body: ListView(children: const [InsightsEntryCard()])),
    'join': () => const InvitationConnectPage(linkCode: ''),
    'week-menu': () => const WeekMenuPage(),
    'chat-empty': () => Scaffold(
      body: ChatEmptyState(
        samples: const ['Что приготовить на ужин?', 'Чего не хватает дома?'],
        onSampleTap: (_) {},
      ),
    ),
    'list-actions': () => Scaffold(
      body: ListView(
        children: [
          ListActionsCard(
            actions: ListActionParser.parse(
              '<actions>[{"do":"add","list":"L1","name":"Свёкла","quantity":500,"unit":"g"},'
              '{"do":"update","item":"L1-1","quantity":3},'
              '{"do":"bought","item":"L1-2","value":true},'
              '{"do":"delete","item":"L1-3"},'
              '{"do":"create","name":"Пикник","items":[{"name":"Уголь"}]}]</actions>',
              UserLists([ListModel.fromJson(listJson(shop.items))]),
            ).actions,
            busy: false,
            onApply: () {},
          ),
        ],
      ),
    ),
    'soon': () => Scaffold(
      body: SoonProducts(
        products: const [
          PopularProductEntity(
            name: 'Молоко',
            quantity: 12,
            howOftenEnds: 4,
            currentDay: 0.9,
          ),
          PopularProductEntity(
            name: 'Корм для кошки',
            quantity: 4,
            howOftenEnds: 0,
            currentDay: 0,
          ),
        ],
        isLoading: false,
        failure: null,
        onDismiss: (_) {},
        onAdd: (_) {},
      ),
    ),
  };

  for (final MapEntry(key: name, value: build) in screens.entries) {
    for (final (mode, scale, dark, size) in [
      ('light', 1.0, false, const Size(390, 844)),
      ('dark', 1.0, true, const Size(390, 844)),
      ('large', 1.6, false, const Size(320, 640)),
    ]) {
      testWidgets('$name fits: $mode', (tester) async {
        await pumpScreen(
          tester,
          build(),
          size: size,
          textScale: scale,
          dark: dark,
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await shot(tester, '$name-$mode');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('week menu: servings change amounts, rows can be unticked', (
    t,
  ) async {
    await pumpScreen(t, const WeekMenuPage(), size: const Size(390, 6000));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('5040 г · 21 блюдо'), findsOne);
    await shot(t, 'week-menu-full');

    await t.tap(find.byIcon(PhosphorIconsBold.plus));
    await t.pump();
    expect(find.text('7560 г · 21 блюдо'), findsOne);

    expect(find.text('Добавить в список: 4'), findsOne);
    await t.tap(find.text('7560 г · 21 блюдо'));
    await t.pump();
    expect(find.text('Добавить в список: 3'), findsOne);
  });

  testWidgets('tile: tap buys, long press and dots open the card', (t) async {
    final calls = <String>[];
    final store = await loadedStore(t);
    await pumpScreen(
      t,
      Center(
        child: SizedBox(
          width: 110,
          height: 160,
          child: ProductTile(
            product: store.toBuy.first,
            onToggle: () => calls.add('toggle'),
            onEdit: () => calls.add('edit'),
          ),
        ),
      ),
    );
    await t.tap(find.text('Молоко'));
    await t.longPress(find.text('Молоко'));
    await t.tap(find.byType(IconButton));
    expect(calls, ['toggle', 'edit', 'edit']);
    expect(find.text('2 л'), findsOneWidget);
  });

  for (final (used, opensPremium) in [(4, false), (5, true)]) {
    testWidgets('new list with $used of 5 free lists used', (t) async {
      premium.statusResult = Right(subscription(used: used));
      final groups = GetIt.I<GroupsStore>() as _Groups;
      await pumpScreen(
        t,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showCreateGroupSheet(context, store: groups),
            child: const Text('open'),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      // Вход по коду доступен и при исчерпанном лимите.
      expect(find.text('У меня есть код приглашения'), findsOne);

      await t.enterText(find.byType(TextField), 'Дача');
      await t.tap(find.text('Создать'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(
        find.text('premium-screen'),
        opensPremium ? findsOne : findsNothing,
      );
      expect(groups.created, opensPremium ? isEmpty : ['Дача']);
    });
  }

  testWidgets('home: a list is renamed from its menu', (t) async {
    final groups = GetIt.I<GroupsStore>() as _Groups;
    await pumpScreen(t, const GroupsPage());
    await t.tap(find.byTooltip('Ещё: Дача'));
    await t.pumpAndSettle();
    await t.tap(find.text('Переименовать список'));
    await t.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Дача'), findsOne);

    // Без связи с сервером шторка остаётся открытой с набранным названием.
    groups.renameFailure = const NetworkFailure();
    await t.enterText(find.byType(TextField), ' Гараж ');
    await t.tap(find.text('Сохранить'));
    await t.pumpAndSettle();
    expect(find.text(' Гараж '), findsOne);
    expect(groups.renamed, isEmpty);
    await shot(t, 'rename-failed');

    groups.renameFailure = null;
    await t.tap(find.text('Сохранить'));
    await t.pumpAndSettle();
    expect(groups.renamed, [('l-2', 'Гараж')]);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Гараж'), findsOne);
  });

  testWidgets('list: the title follows the rename', (t) async {
    await pumpScreen(t, const ListPage(listId: 'l-1', listName: 'Продукты'));
    await t.tap(find.byTooltip('Ещё'));
    await t.pumpAndSettle();
    await t.tap(find.text('Переименовать список'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, 'Гараж');
    await t.tap(find.text('Сохранить'));
    await t.pumpAndSettle();
    expect(find.text('Гараж'), findsOne);
    expect(find.text('Продукты'), findsNothing);
  });

  for (final active in [false, true]) {
    testWidgets('insights entry: Premium $active', (t) async {
      premium.statusResult = Right(subscription(premium: active));
      await GetIt.I<SubscriptionStore>().refresh();
      await pumpScreen(t, const Scaffold(body: InsightsEntryCard()));
      expect(
        find.byIcon(PhosphorIconsBold.lockSimple),
        active ? findsNothing : findsOne,
      );
      await t.tap(find.text('Инсайты'));
      await t.pumpAndSettle();
      expect(find.text('premium-screen'), active ? findsNothing : findsOne);
      expect(find.text('insights-screen'), active ? findsOne : findsNothing);
    });
  }

  testWidgets('insights entry: locked in a plan without insights', (t) async {
    premium.statusResult = Right(
      subscription(premium: true, plan: 'Solo', insights: false),
    );
    await GetIt.I<SubscriptionStore>().refresh();
    await pumpScreen(t, const Scaffold(body: InsightsEntryCard()));
    expect(find.byIcon(PhosphorIconsBold.lockSimple), findsOne);
    await t.tap(find.text('Инсайты'));
    await t.pumpAndSettle();
    expect(find.text('premium-screen'), findsOne);
  });

  testWidgets('shop mode: the big button stays in place', (t) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    final store = await loadedStore(t);
    await pumpScreen(t, ShopModePage(store: store));
    final place = t.getCenter(find.text('Взято'));
    for (var left = store.toBuy.length; left > 0; left--) {
      await t.tapAt(place);
      await t.pump();
      expect(store.toBuy, hasLength(left - 1));
    }
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('quick add: keyboard closes on tap outside, stays on +', (
    t,
  ) async {
    await pumpScreen(
      t,
      Scaffold(
        body: const Text('outside'),
        bottomNavigationBar: QuickAddBar(onSubmit: (_) async => ''),
      ),
    );
    await t.enterText(find.byType(TextField), 'Молоко');
    await t.tap(find.byType(IconButton));
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isTrue);
    await t.tap(find.text('outside'));
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isFalse);
  });

  testWidgets('list: messages and keyboard do not cover the input', (t) async {
    await loadedStore(t);
    await pumpScreen(t, const ListPage(listId: 'l-1', listName: 'Продукты'));
    final input = find.byType(QuickAddBar);

    PoraSnackbar.show(t.element(input), message: 'Сохранено');
    await t.pumpAndSettle();
    expect(
      t.getRect(find.text('Сохранено')).bottom,
      lessThanOrEqualTo(t.getRect(input).top),
    );

    t.view.viewInsets = FakeViewPadding(bottom: 300 * t.view.devicePixelRatio);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    final screen = t.view.physicalSize.height / t.view.devicePixelRatio;
    expect(t.getRect(input).bottom, lessThanOrEqualTo(screen - 300));
  });

  testWidgets('list: search opens on top and offers to add what is missing', (
    t,
  ) async {
    await loadedStore(t);
    await pumpScreen(t, const ListPage(listId: 'l-1', listName: 'Продукты'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(PhosphorIconsRegular.magnifyingGlass));
    await t.pumpAndSettle();
    expect(find.byType(QuickAddBar), findsNothing);
    final field = find.byType(TextField);
    expect(t.getRect(field).top, lessThan(80));

    await t.enterText(field, 'мол');
    await t.pumpAndSettle();
    expect(find.byType(ProductTile), findsOne);

    await t.enterText(field, 'Кефир');
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Добавить «Кефир»'));
    await t.pump(const Duration(milliseconds: 300));
    expect(shop.items.map((i) => i['name']), contains('Кефир'));
    // Поиск закрылся, весь список снова на экране.
    expect(find.byType(QuickAddBar), findsOne);
  });

  testWidgets('list: system back closes the search first', (t) async {
    await loadedStore(t);
    await pumpScreen(t, const ListPage(listId: 'l-1', listName: 'Продукты'));
    await t.tap(find.byIcon(PhosphorIconsRegular.magnifyingGlass));
    await t.pump();
    await t.binding.handlePopRoute();
    await t.pump();
    expect(find.byType(QuickAddBar), findsOne);
  });

  testWidgets('list: the recipe button is always visible', (t) async {
    await loadedStore(t);
    await pumpScreen(t, const ListPage(listId: 'l-1', listName: 'Продукты'));
    expect(find.text('Добавить из рецепта').hitTestable(), findsOne);
  });

  testWidgets('home: the menu lists everything a shared list can do', (
    t,
  ) async {
    await pumpScreen(t, const GroupsPage(), size: const Size(390, 844));
    await t.tap(find.byIcon(PhosphorIconsBold.dotsThree).first);
    await t.pumpAndSettle();
    await shot(t, 'home-menu');
    for (final label in [
      'Добавить',
      'В магазин',
      'Добавить из рецепта',
      'Участники',
      'Пригласить',
      'Удалить список',
    ]) {
      expect(find.text(label), findsOne, reason: label);
    }
  });

  testWidgets('home: a personal empty list has no shop, no family items', (
    t,
  ) async {
    await pumpScreen(t, const GroupsPage(), size: const Size(390, 844));
    await t.tap(find.byIcon(PhosphorIconsBold.dotsThree).at(3));
    await t.pumpAndSettle();
    expect(find.text('Добавить из рецепта'), findsOne);
    for (final label in ['В магазин', 'Участники', 'Пригласить']) {
      expect(find.text(label), findsNothing, reason: label);
    }
  });

  testWidgets('recipe import: no add button before a recipe is parsed', (
    t,
  ) async {
    await pumpScreen(t, const RecipeImportPage(lid: 'l-1'));
    expect(find.text('Разобрать'), findsOne);
    expect(find.byType(PoraPrimaryButton), findsNothing);
  });

  for (final active in [false, true]) {
    Future<void> arrange() async {
      premium.statusResult = Right(subscription(premium: active));
      await GetIt.I<SubscriptionStore>().refresh();
    }

    void expectGate() {
      expect(find.text('premium-screen'), active ? findsNothing : findsOne);
      expect(find.text('recipe-screen'), active ? findsOne : findsNothing);
    }

    testWidgets('recipe import from the list: Premium $active', (t) async {
      await arrange();
      await loadedStore(t);
      await pumpScreen(t, const ListPage(listId: 'l-1', listName: 'Продукты'));
      await t.tap(find.text('Добавить из рецепта'));
      await t.pumpAndSettle();
      expectGate();
    });

    testWidgets('recipe import from the home menu: Premium $active', (t) async {
      await arrange();
      await pumpScreen(t, const GroupsPage(), size: const Size(390, 844));
      await t.tap(find.byIcon(PhosphorIconsBold.dotsThree).first);
      await t.pumpAndSettle();
      await t.tap(find.text('Добавить из рецепта'));
      await t.pumpAndSettle();
      expectGate();
    });
  }

  testWidgets('recipe import: parsing needs Premium', (t) async {
    await pumpScreen(t, const RecipeImportPage(lid: 'l-1'));
    await t.enterText(find.byType(TextField), 'https://example.com/soup');
    await t.pump();
    await t.tap(find.text('Разобрать'));
    await t.pumpAndSettle();
    expect(find.text('premium-screen'), findsOne);
  });

  testWidgets('home without lists offers an invite code', (t) async {
    GetIt.I<GroupsStore>().groups.clear();
    await pumpScreen(t, const GroupsPage());
    expect(find.text('У меня есть код приглашения'), findsOne);
  });

  for (final (mode, scale, size) in [
    ('light', 1.0, const Size(390, 844)),
    ('large', 1.6, const Size(320, 640)),
  ]) {
    testWidgets('shop mode: take, undo, postpone ($mode)', (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (_) async => null,
      );
      final store = await loadedStore(t);
      await pumpScreen(
        t,
        ShopModePage(store: store),
        size: size,
        textScale: scale,
      );
      await shot(t, 'shop-$mode');
      expect(find.text('Молоко'), findsOneWidget);

      await t.tap(find.text('Взято'));
      await t.pump();
      expect(store.toBuy.first.id, '2');
      await t.tap(find.text('Вернуть: Молоко'));
      await t.pump();
      expect(store.toBuy.first.id, '1');

      await t.tap(find.textContaining('Позже'));
      await t.pump();
      expect(find.text('Хлеб бородинский нарезанный'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 3));
    });
  }

  /// Проходит подсказки до конца и возвращает их заголовки.
  Future<List<String>> walkHints(WidgetTester t, String name) async {
    final titles = <String>[];
    // Загрузка экрана и появление подсказки занимают несколько кадров.
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    while (find.byKey(CoachMarks.nextKey).evaluate().isNotEmpty) {
      final title = find
          .descendant(of: find.byType(CoachMarks), matching: find.byType(Text))
          .first;
      titles.add(t.widget<Text>(title).data!);
      await shot(t, 'hint-$name-${titles.length}');
      expect(t.takeException(), isNull);
      expect(find.byKey(CoachMarks.nextKey).hitTestable(), findsOne);
      await t.tap(find.byKey(CoachMarks.nextKey));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
    }
    return titles;
  }

  Future<void> freshHints([List<HintTour> seen = const []]) async {
    await GetIt.I<HintTourPrefs>().reset();
    for (final tour in seen) {
      await GetIt.I<HintTourPrefs>().markSeen(tour);
    }
  }

  for (final (mode, scale, size) in [
    ('light', 1.0, const Size(390, 844)),
    ('large', 1.6, const Size(320, 640)),
  ]) {
    testWidgets('hints: the list shows recipe import ($mode)', (t) async {
      await freshHints();
      await loadedStore(t);
      await pumpScreen(
        t,
        const ListPage(listId: 'l-1', listName: 'Продукты'),
        size: size,
        textScale: scale,
      );
      await t.pump(const Duration(milliseconds: 500));
      final titles = await walkHints(t, 'list-$mode');
      expect(titles, hasLength(5));
      expect(titles.last, 'Товары из рецепта');
    });

    testWidgets('hints: shop mode ($mode)', (t) async {
      await freshHints();
      final store = await loadedStore(t);
      await pumpScreen(
        t,
        ShopModePage(store: store),
        size: size,
        textScale: scale,
      );
      await t.pump(const Duration(milliseconds: 500));
      expect(await walkHints(t, 'shop-$mode'), [
        'Взяли товар?',
        'Ещё не дошли до полки?',
      ]);
    });

    testWidgets('hints: the Pora tab ($mode)', (t) async {
      await freshHints();
      GetIt.I
        ..registerSingleton<StatisticsStore>(_Statistics())
        ..registerSingleton<GetBriefUseCase>(NoBrief())
        ..registerSingleton(
          TipTopicsStore(prefs: TipTopicsPrefs(FakeLocalDB())),
        )
        ..registerSingleton(
          TipQueue(
            generate: GenerateTipsUseCase(
              repository: FakeAi(['Храните зелень в воде.']),
            ),
          ),
        );
      await pumpScreen(
        t,
        const PredictionsPage(),
        size: size,
        textScale: scale,
      );
      await t.pump(const Duration(milliseconds: 500));
      expect(await walkHints(t, 'pora-$mode'), [
        'Что скоро закончится',
        'Инсайты',
        'Помощник',
        'Меню на неделю',
      ]);
    });
  }

  testWidgets('hints: who knows the list sees only recipe import', (t) async {
    await freshHints([HintTour.list]);
    await loadedStore(t);
    await pumpScreen(t, const ListPage(listId: 'l-1', listName: 'Продукты'));
    await t.pump(const Duration(milliseconds: 500));
    expect(await walkHints(t, 'recipe-only'), ['Товары из рецепта']);
  });

  testWidgets('list opened to add an item shows the keyboard', (t) async {
    await loadedStore(t);
    await pumpScreen(t, const ListPage(listId: 'l-1', entry: ListEntry.add));
    expect(t.testTextInput.isVisible, isTrue);

    await pumpScreen(t, const ListPage(key: ValueKey(2), listId: 'l-1'));
    expect(t.testTextInput.isVisible, isFalse);
  });

  testWidgets('shop mode: runs a shopping trip outside the app', (t) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    final store = await loadedStore(t);
    await pumpScreen(t, ShopModePage(store: store));
    expect(ShoppingTripService.instance.activeListId, 'l-1');

    await t.pumpWidget(const SizedBox());
    expect(ShoppingTripService.instance.activeListId, isNull);
  });

  testWidgets('call family: only in a list shared with someone', (t) async {
    final groups = GetIt.I<GroupsStore>().groups;
    final button = find.text('Позвать семью');

    shop.items = [];
    await pumpScreen(t, const ListPage(listId: 'l-1'));
    expect(button, findsOne);

    await pumpScreen(t, const ListPage(key: ValueKey(2), listId: 'l-2'));
    expect(button, findsNothing);

    groups[0] = GroupEntity(
      list: groups[0].list,
      familyId: 'f',
      members: [_member('u-1')],
    );
    await pumpScreen(t, const ListPage(key: ValueKey(3), listId: 'l-1'));
    expect(button, findsNothing);
  });

  for (final (result, message) in <(Either<Failure, int>, String)>[
    (Right(2), 'Семья получила уведомление'),
    (Right(0), 'Ни у кого в семье не включены уведомления'),
    (Left(const RateLimitFailure(message: '')), 'Семья уже знает'),
    (Left(const NetworkFailure()), 'Нет интернета'),
    (Left(const UnexpectedFailure('raw')), 'Не удалось позвать семью'),
    (
      Left(const ApiFailure(code: ApiErrorCode.forbidden, message: '')),
      'Нет доступа',
    ),
  ]) {
    final outcome = result.fold<Object>((f) => f.runtimeType, (n) => n);
    testWidgets('call family: $outcome → $message', (t) async {
      shop.tripResult = result;
      await pumpScreen(t, const ListPage(listId: 'l-1'));
      await t.tap(find.text('Позвать семью'));
      await t.pumpAndSettle();
      expect(find.textContaining(message), findsOne);
      expect(find.textContaining('raw'), findsNothing);
    });
  }

  testWidgets('item: the notification goes to everyone or to the chosen', (
    t,
  ) async {
    final groups = GetIt.I<GroupsStore>().groups;
    groups[0] = GroupEntity(
      list: groups[0].list,
      familyId: 'f',
      members: [_member('u-1'), _member('Мама'), _member('Папа')],
    );
    Future<void> send({String? to}) async {
      final row = find.text('Напомнить другим');
      await t.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(row);
      await t.pumpAndSettle();
      expect(find.text('u-1'), findsNothing);
      if (to != null) await t.tap(find.text(to));
      await t.pump();
      await t.tap(find.byType(ElevatedButton).last);
      await t.pumpAndSettle();
    }

    await pumpScreen(t, const ItemDetailPage(itemId: '1', listId: 'l-1'));
    await send();
    await send(to: 'Мама');
    expect(shop.notified, [
      null,
      ['Мама'],
    ]);
  });

  testWidgets('item: no notification in a personal list', (t) async {
    await pumpScreen(
      t,
      const ItemDetailPage(itemId: '1', listId: 'l-2'),
      size: const Size(390, 1600),
    );
    expect(find.text('Удалить из списка'), findsOne);
    expect(find.text('Напомнить другим'), findsNothing);
  });

  testWidgets('shop mode: the screen stays on until it closes', (t) async {
    final calls = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      KeepScreenOn.channel,
      (call) async {
        calls.add(call.arguments);
        return null;
      },
    );
    final store = await loadedStore(t);
    await pumpScreen(t, ShopModePage(store: store));
    expect(calls, [true]);
    await t.pumpWidget(const SizedBox());
    expect(calls, [true, false]);
  });

  for (final name in ['home', 'list', 'settings', 'auth', 'password-auth']) {
    for (final (mode, scale, dark, size) in [
      ('light', 1.0, false, const Size(390, 844)),
      ('dark', 1.0, true, const Size(390, 844)),
      ('large', 1.6, false, const Size(320, 640)),
    ]) {
      testWidgets('$name fits in winter: $mode', (t) async {
        final before = WinterSeason.now;
        WinterSeason.now = () => DateTime(2026, 12, 27);
        addTearDown(() => WinterSeason.now = before);
        await pumpScreen(
          t,
          screens[name]!(),
          size: size,
          textScale: scale,
          dark: dark,
        );
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await t.pump(const Duration(milliseconds: 300));
        await shot(t, 'winter-$name-$mode');
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('shop mode: shows what the family has just added', (t) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    final store = await loadedStore(t);
    await pumpScreen(t, ShopModePage(store: store), textScale: 1.6);

    shop.items = [...shop.items, itemJson('10', 'Сметана')];
    await t.runAsync(() => store.getConcreteList(lid: 'l-1'));
    await t.pump();
    expect(find.text('Добавили: Сметана'), findsOne);
    expect(t.takeException(), isNull);

    await t.tap(find.text('Взято'));
    await t.pump();
    expect(find.textContaining('Добавили'), findsNothing);
    await t.pump(const Duration(seconds: 3));
  });
}

class _Statistics implements StatisticsStore {
  @override
  List<PopularProductEntity> get dueSoon => const [
    PopularProductEntity(
      name: 'Кофе',
      quantity: 4,
      howOftenEnds: 7,
      currentDay: 0.9,
    ),
  ];

  @override
  bool get isPopularLoading => false;

  @override
  Failure? get popularError => null;

  @override
  ObservableList<ProductEntity> get allProducts => ObservableList();

  @override
  Future<void> loadAll({bool force = false}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Подсказки уже просмотрены: снимки экранов без затемнения.
Future<HintTourPrefs> _seenHints() async {
  final prefs = HintTourPrefs(FakeLocalDB());
  for (final tour in HintTour.values) {
    await prefs.markSeen(tour);
  }
  return prefs;
}
