import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/friends/data/friends_remote.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/presentation/screen/friend_activity_screen.dart';
import 'package:pora/core/features/friends/presentation/screen/friends_screen.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/friends/presentation/widgets/friends_button.dart';
import 'package:pora/core/features/friends/presentation/widgets/invite_friends.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/features/families/data/models/member_model.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_store.dart';

import '../helpers/fake_friends.dart';
import '../helpers/fake_repositories.dart';
import '../helpers/pora_harness.dart';

class _Groups extends GroupsStore {
  int loads = 0;

  @override
  Future<void> load() async => loads++;
}

GroupEntity _group(String name, {String? familyId, String member = 'u-1'}) =>
    GroupEntity(
      familyId: familyId,
      members: [
        if (familyId != null)
          MemberModel(
            id: member,
            name: member,
            joinedAt: '2026-01-01',
            colorCode: '0xFF64B5F6',
          ),
      ],
      list: ListModel.fromJson(listJson(const [], id: 'l-$name', name: name)),
    );

const _phone = Size(390, 1800);

void main() {
  late FakeFriends remote;
  late _Groups groups;

  setUpAll(loadPoraFonts);

  setUp(() {
    remote = FakeFriends();
    groups = _Groups()..currentUserId = 'u-1';
    groups.groups.addAll([
      _group('Продукты', familyId: 'f'),
      _group('Ремонт', familyId: 'g', member: 'mama'),
      _group('Личный'),
    ]);
    GetIt.I
      ..registerSingleton<FriendsRemote>(remote)
      ..registerSingleton(FriendsStore(remote: remote))
      ..registerSingleton<GroupsStore>(groups)
      ..registerSingleton<ConnectivityStore>(ConnectivityStore());
  });

  tearDown(GetIt.I.reset);

  for (final (mode, scale, dark, size) in [
    ('light', 1.0, false, const Size(390, 1500)),
    ('dark', 1.0, true, const Size(390, 844)),
    ('large', 1.6, false, const Size(320, 2600)),
  ]) {
    testWidgets('friends fits: $mode', (t) async {
      await pumpScreen(
        t,
        const FriendsPage(),
        size: size,
        textScale: scale,
        dark: dark,
      );
      await shot(t, 'friends-$mode');
      expect(find.text('Мама'), findsWidgets);
      expect(t.takeException(), isNull);
    });

    testWidgets('activity fits: $mode', (t) async {
      remote.activityResult = Right(friendActivity(sharedOnly: true));
      await pumpScreen(
        t,
        const FriendActivityPage(userId: 'mama', name: 'Мама'),
        size: size,
        textScale: scale,
        dark: dark,
      );
      await shot(t, 'friend-activity-$mode');
      expect(find.text('42'), findsOne);
      expect(t.takeException(), isNull);
    });

    testWidgets('add friend sheet fits: $mode', (t) async {
      await pumpScreen(
        t,
        const FriendsPage(),
        size: Size(size.width, 844),
        textScale: scale,
        dark: dark,
      );
      await t.tap(find.byIcon(PhosphorIconsRegular.userPlus));
      await t.pumpAndSettle();
      await shot(t, 'friend-add-$mode');
      expect(find.text(friendsOverview.code), findsOne);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('invitation: accepting opens the list for me', (t) async {
    await pumpScreen(t, const FriendsPage(), size: _phone);
    await t.tap(find.text('Принять').first);
    await t.pumpAndSettle();
    expect(remote.calls, ['invitation i-1 true']);
    expect(groups.loads, 1);
  });

  testWidgets('request: decline', (t) async {
    await pumpScreen(t, const FriendsPage(), size: _phone);
    await t.tap(find.text('Отклонить').last);
    await t.pumpAndSettle();
    expect(remote.calls, ['request r-1 false']);
    expect(groups.loads, 0);
  });

  testWidgets('add by code: mistakes stay in the sheet, success closes it', (
    t,
  ) async {
    await pumpScreen(t, const FriendsPage(), size: _phone);
    await t.tap(find.byIcon(PhosphorIconsRegular.userPlus));
    await t.pumpAndSettle();
    final field = find.byType(TextField);
    Future<void> submit(String code) async {
      await t.enterText(field, code);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
    }

    String error() => t.widget<TextField>(field).decoration!.errorText ?? '';

    await submit('!');
    expect(remote.calls, isEmpty);
    expect(error(), isNotEmpty);

    remote.failure = const ApiFailure(
      code: ApiErrorCode.conflict,
      message: 'raw',
    );
    await submit('aB3dE5fG7hJ8');
    expect(error(), isNotEmpty);
    expect(error(), isNot(contains('raw')));

    remote.failure = null;
    await submit('aB3dE5fG7hJ8');
    expect(field, findsNothing);
    expect(remote.calls.last, 'code aB3dE5fG7hJ8');
  });

  testWidgets('activity: invite a friend to a shared list only', (t) async {
    await pumpScreen(
      t,
      const FriendActivityPage(userId: 'mama', name: 'Мама'),
      size: _phone,
    );
    await t.tap(find.text('Позвать в список'));
    await t.pumpAndSettle();
    await shot(t, 'friend-invite');
    expect(find.text('Личный'), findsNothing);
    expect(find.text('Уже в списке'), findsOne);
    await t.tap(find.text('Пригласить'));
    await t.pumpAndSettle();
    expect(remote.calls, contains('invite mama f'));
  });

  testWidgets('activity: a family member can be added as a friend', (t) async {
    await pumpScreen(
      t,
      const FriendActivityPage(userId: 'papa', name: 'Папа'),
      size: _phone,
    );
    await t.tap(find.text('Добавить в друзья'));
    await t.pumpAndSettle();
    expect(remote.calls, contains('add papa'));
  });

  testWidgets('activity: nothing to do with myself', (t) async {
    await pumpScreen(
      t,
      const FriendActivityPage(userId: 'u-1', name: 'Я'),
      size: _phone,
    );
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('activity: closed is explained without a retry', (t) async {
    remote.activityResult = Left(
      const ApiFailure(code: ApiErrorCode.forbidden, message: 'raw'),
    );
    await pumpScreen(
      t,
      const FriendActivityPage(userId: 'x', name: 'Икс'),
      size: _phone,
    );
    expect(find.text('Повторить'), findsNothing);
    expect(find.textContaining('raw'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('activity: removing a friend asks first', (t) async {
    await pumpScreen(
      t,
      const FriendActivityPage(userId: 'mama', name: 'Мама'),
      size: _phone,
    );
    await t.tap(find.byIcon(PhosphorIconsBold.dotsThree));
    await t.pumpAndSettle();
    await t.tap(find.text('Удалить из друзей'));
    await t.pumpAndSettle();
    expect(remote.calls, isNot(contains('remove mama')));
    await shot(t, 'friend-remove');
    await t.tap(find.text('Удалить из друзей').last);
    await t.pumpAndSettle();
    expect(remote.calls, contains('remove mama'));
  });

  testWidgets('invite page: friends are invited without a code', (t) async {
    await GetIt.I<FriendsStore>().load();
    await pumpScreen(
      t,
      const Scaffold(body: InviteFriendsSection(familyId: 'g')),
      size: _phone,
    );
    expect(find.text('Уже в списке'), findsOne);
    remote.overview = const FriendsOverview(
      code: 'c',
      friends: [
        Friend(
          user: FriendUser(id: 'u-2', name: 'Костя'),
          invitedFamilyIds: ['g'],
        ),
      ],
    );
    await t.tap(find.text('Пригласить'));
    await t.pumpAndSettle();
    expect(remote.calls, ['invite u-2 g']);
    expect(find.text('Пригласить'), findsNothing);
  });

  testWidgets('home button counts who waits for an answer', (t) async {
    final store = GetIt.I<FriendsStore>();
    await pumpScreen(t, Scaffold(body: FriendsButton(onTap: () {})));
    expect(find.text('2'), findsNothing);
    await store.load();
    await t.pump();
    expect(find.text('2'), findsOne);
  });
}
