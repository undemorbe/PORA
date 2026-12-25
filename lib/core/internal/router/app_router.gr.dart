// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i23;
import 'package:collection/collection.dart' as _i27;
import 'package:material_ui/material_ui.dart' as _i24;
import 'package:pora/core/features/auth_and_validation/presentation/controller/auth_store.dart'
    as _i28;
import 'package:pora/core/features/auth_and_validation/presentation/screens/auth_otp_confirm.dart'
    as _i14;
import 'package:pora/core/features/auth_and_validation/presentation/screens/auth_screen.dart'
    as _i3;
import 'package:pora/core/features/families/domain/entity/member.dart' as _i25;
import 'package:pora/core/features/families/presentation/screen/members_screen.dart'
    as _i12;
import 'package:pora/core/features/groups/presentation/screen/groups_screen.dart'
    as _i4;
import 'package:pora/core/features/insights/presentation/screen/insights_screen.dart'
    as _i6;
import 'package:pora/core/features/invitation/presentation/screen/connection_to_other/household_connection_screen.dart'
    as _i7;
import 'package:pora/core/features/invitation/presentation/screen/household_screen.dart'
    as _i8;
import 'package:pora/core/features/item_detail/presentation/screen/item_detail_screen.dart'
    as _i9;
import 'package:pora/core/features/lists/domain/list_entry.dart' as _i26;
import 'package:pora/core/features/lists/presentation/screen/concrete_list_screen.dart'
    as _i10;
import 'package:pora/core/features/lists/presentation/screen/shop_mode_screen.dart'
    as _i19;
import 'package:pora/core/features/lists/presentation/store/lists_store.dart'
    as _i29;
import 'package:pora/core/features/notifications/presentation/screen/notifications_screen.dart'
    as _i13;
import 'package:pora/core/features/onboarding/presentation/screen/help_screen.dart'
    as _i5;
import 'package:pora/core/features/predictions_ai/presentation/screen/ai_config_screen.dart'
    as _i2;
import 'package:pora/core/features/predictions_ai/presentation/screen/predictions_screen.dart'
    as _i15;
import 'package:pora/core/features/recipe/presentation/screen/recipe_import_screen.dart'
    as _i17;
import 'package:pora/core/features/settings/presentation/screen/advanced_settings_screen.dart'
    as _i1;
import 'package:pora/core/features/settings/presentation/screen/settings_screen.dart'
    as _i18;
import 'package:pora/core/features/shell/presentation/screen/main_shell_screen.dart'
    as _i11;
import 'package:pora/core/features/splash/presentation/screen/splash.dart'
    as _i20;
import 'package:pora/core/features/subscription/presentation/screen/premium_screen.dart'
    as _i16;
import 'package:pora/core/features/user/presentation/screens/user_create_profile_screen.dart'
    as _i21;
import 'package:pora/core/features/week_menu/presentation/screen/week_menu_screen.dart'
    as _i22;

/// generated route for
/// [_i1.AdvancedSettingsPage]
class AdvancedSettingsRoute extends _i23.PageRouteInfo<void> {
  const AdvancedSettingsRoute({List<_i23.PageRouteInfo>? children})
    : super(AdvancedSettingsRoute.name, initialChildren: children);

  static const String name = 'AdvancedSettingsRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i1.AdvancedSettingsPage();
    },
  );
}

/// generated route for
/// [_i2.AiConfigPage]
class AiConfigRoute extends _i23.PageRouteInfo<void> {
  const AiConfigRoute({List<_i23.PageRouteInfo>? children})
    : super(AiConfigRoute.name, initialChildren: children);

  static const String name = 'AiConfigRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i2.AiConfigPage();
    },
  );
}

/// generated route for
/// [_i3.AuthPage]
class AuthRoute extends _i23.PageRouteInfo<void> {
  const AuthRoute({List<_i23.PageRouteInfo>? children})
    : super(AuthRoute.name, initialChildren: children);

  static const String name = 'AuthRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i3.AuthPage();
    },
  );
}

/// generated route for
/// [_i4.GroupsPage]
class GroupsRoute extends _i23.PageRouteInfo<void> {
  const GroupsRoute({List<_i23.PageRouteInfo>? children})
    : super(GroupsRoute.name, initialChildren: children);

  static const String name = 'GroupsRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i4.GroupsPage();
    },
  );
}

/// generated route for
/// [_i5.HelpPage]
class HelpRoute extends _i23.PageRouteInfo<void> {
  const HelpRoute({List<_i23.PageRouteInfo>? children})
    : super(HelpRoute.name, initialChildren: children);

  static const String name = 'HelpRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i5.HelpPage();
    },
  );
}

/// generated route for
/// [_i6.InsightsPage]
class InsightsRoute extends _i23.PageRouteInfo<void> {
  const InsightsRoute({List<_i23.PageRouteInfo>? children})
    : super(InsightsRoute.name, initialChildren: children);

  static const String name = 'InsightsRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i6.InsightsPage();
    },
  );
}

/// generated route for
/// [_i7.InvitationConnectPage]
class InvitationConnectRoute
    extends _i23.PageRouteInfo<InvitationConnectRouteArgs> {
  InvitationConnectRoute({
    _i24.Key? key,
    required String linkCode,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         InvitationConnectRoute.name,
         args: InvitationConnectRouteArgs(key: key, linkCode: linkCode),
         rawPathParams: {'link_code': linkCode},
         initialChildren: children,
       );

  static const String name = 'InvitationConnectRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<InvitationConnectRouteArgs>(
        orElse: () => InvitationConnectRouteArgs(
          linkCode: pathParams.getString('link_code'),
        ),
      );
      return _i7.InvitationConnectPage(key: args.key, linkCode: args.linkCode);
    },
  );
}

class InvitationConnectRouteArgs {
  const InvitationConnectRouteArgs({this.key, required this.linkCode});

  final _i24.Key? key;

  final String linkCode;

  @override
  String toString() {
    return 'InvitationConnectRouteArgs{key: $key, linkCode: $linkCode}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! InvitationConnectRouteArgs) return false;
    return key == other.key && linkCode == other.linkCode;
  }

  @override
  int get hashCode => key.hashCode ^ linkCode.hashCode;
}

/// generated route for
/// [_i8.InvitePage]
class InviteRoute extends _i23.PageRouteInfo<InviteRouteArgs> {
  InviteRoute({
    _i24.Key? key,
    required String familyId,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         InviteRoute.name,
         args: InviteRouteArgs(key: key, familyId: familyId),
         initialChildren: children,
       );

  static const String name = 'InviteRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<InviteRouteArgs>();
      return _i8.InvitePage(key: args.key, familyId: args.familyId);
    },
  );
}

class InviteRouteArgs {
  const InviteRouteArgs({this.key, required this.familyId});

  final _i24.Key? key;

  final String familyId;

  @override
  String toString() {
    return 'InviteRouteArgs{key: $key, familyId: $familyId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! InviteRouteArgs) return false;
    return key == other.key && familyId == other.familyId;
  }

  @override
  int get hashCode => key.hashCode ^ familyId.hashCode;
}

/// generated route for
/// [_i9.ItemDetailPage]
class ItemDetailRoute extends _i23.PageRouteInfo<ItemDetailRouteArgs> {
  ItemDetailRoute({
    _i24.Key? key,
    required String itemId,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         ItemDetailRoute.name,
         args: ItemDetailRouteArgs(key: key, itemId: itemId),
         initialChildren: children,
       );

  static const String name = 'ItemDetailRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ItemDetailRouteArgs>();
      return _i9.ItemDetailPage(key: args.key, itemId: args.itemId);
    },
  );
}

class ItemDetailRouteArgs {
  const ItemDetailRouteArgs({this.key, required this.itemId});

  final _i24.Key? key;

  final String itemId;

  @override
  String toString() {
    return 'ItemDetailRouteArgs{key: $key, itemId: $itemId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ItemDetailRouteArgs) return false;
    return key == other.key && itemId == other.itemId;
  }

  @override
  int get hashCode => key.hashCode ^ itemId.hashCode;
}

/// generated route for
/// [_i10.ListPage]
class ListRoute extends _i23.PageRouteInfo<ListRouteArgs> {
  ListRoute({
    _i24.Key? key,
    required String listId,
    String? listName,
    List<_i25.MemberEntity>? members,
    String? ownerId,
    _i26.ListEntry? entry,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         ListRoute.name,
         args: ListRouteArgs(
           key: key,
           listId: listId,
           listName: listName,
           members: members,
           ownerId: ownerId,
           entry: entry,
         ),
         initialChildren: children,
       );

  static const String name = 'ListRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ListRouteArgs>();
      return _i10.ListPage(
        key: args.key,
        listId: args.listId,
        listName: args.listName,
        members: args.members,
        ownerId: args.ownerId,
        entry: args.entry,
      );
    },
  );
}

class ListRouteArgs {
  const ListRouteArgs({
    this.key,
    required this.listId,
    this.listName,
    this.members,
    this.ownerId,
    this.entry,
  });

  final _i24.Key? key;

  final String listId;

  final String? listName;

  final List<_i25.MemberEntity>? members;

  final String? ownerId;

  final _i26.ListEntry? entry;

  @override
  String toString() {
    return 'ListRouteArgs{key: $key, listId: $listId, listName: $listName, members: $members, ownerId: $ownerId, entry: $entry}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ListRouteArgs) return false;
    return key == other.key &&
        listId == other.listId &&
        listName == other.listName &&
        const _i27.ListEquality<_i25.MemberEntity>().equals(
          members,
          other.members,
        ) &&
        ownerId == other.ownerId &&
        entry == other.entry;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      listId.hashCode ^
      listName.hashCode ^
      const _i27.ListEquality<_i25.MemberEntity>().hash(members) ^
      ownerId.hashCode ^
      entry.hashCode;
}

/// generated route for
/// [_i11.MainShellPage]
class MainShellRoute extends _i23.PageRouteInfo<void> {
  const MainShellRoute({List<_i23.PageRouteInfo>? children})
    : super(MainShellRoute.name, initialChildren: children);

  static const String name = 'MainShellRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i11.MainShellPage();
    },
  );
}

/// generated route for
/// [_i12.MembersPage]
class MembersRoute extends _i23.PageRouteInfo<MembersRouteArgs> {
  MembersRoute({
    _i24.Key? key,
    required List<_i25.MemberEntity> members,
    String? ownerId,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         MembersRoute.name,
         args: MembersRouteArgs(key: key, members: members, ownerId: ownerId),
         initialChildren: children,
       );

  static const String name = 'MembersRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<MembersRouteArgs>();
      return _i12.MembersPage(
        key: args.key,
        members: args.members,
        ownerId: args.ownerId,
      );
    },
  );
}

class MembersRouteArgs {
  const MembersRouteArgs({this.key, required this.members, this.ownerId});

  final _i24.Key? key;

  final List<_i25.MemberEntity> members;

  final String? ownerId;

  @override
  String toString() {
    return 'MembersRouteArgs{key: $key, members: $members, ownerId: $ownerId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! MembersRouteArgs) return false;
    return key == other.key &&
        const _i27.ListEquality<_i25.MemberEntity>().equals(
          members,
          other.members,
        ) &&
        ownerId == other.ownerId;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      const _i27.ListEquality<_i25.MemberEntity>().hash(members) ^
      ownerId.hashCode;
}

/// generated route for
/// [_i13.NotificationsPage]
class NotificationsRoute extends _i23.PageRouteInfo<void> {
  const NotificationsRoute({List<_i23.PageRouteInfo>? children})
    : super(NotificationsRoute.name, initialChildren: children);

  static const String name = 'NotificationsRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i13.NotificationsPage();
    },
  );
}

/// generated route for
/// [_i14.OTPConfirmationPage]
class OTPConfirmationRoute
    extends _i23.PageRouteInfo<OTPConfirmationRouteArgs> {
  OTPConfirmationRoute({
    _i24.Key? key,
    required _i28.AuthStore authStore,
    required String destination,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         OTPConfirmationRoute.name,
         args: OTPConfirmationRouteArgs(
           key: key,
           authStore: authStore,
           destination: destination,
         ),
         initialChildren: children,
       );

  static const String name = 'OTPConfirmationRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OTPConfirmationRouteArgs>();
      return _i14.OTPConfirmationPage(
        key: args.key,
        authStore: args.authStore,
        destination: args.destination,
      );
    },
  );
}

class OTPConfirmationRouteArgs {
  const OTPConfirmationRouteArgs({
    this.key,
    required this.authStore,
    required this.destination,
  });

  final _i24.Key? key;

  final _i28.AuthStore authStore;

  final String destination;

  @override
  String toString() {
    return 'OTPConfirmationRouteArgs{key: $key, authStore: $authStore, destination: $destination}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OTPConfirmationRouteArgs) return false;
    return key == other.key &&
        authStore == other.authStore &&
        destination == other.destination;
  }

  @override
  int get hashCode => key.hashCode ^ authStore.hashCode ^ destination.hashCode;
}

/// generated route for
/// [_i15.PredictionsPage]
class PredictionsRoute extends _i23.PageRouteInfo<void> {
  const PredictionsRoute({List<_i23.PageRouteInfo>? children})
    : super(PredictionsRoute.name, initialChildren: children);

  static const String name = 'PredictionsRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i15.PredictionsPage();
    },
  );
}

/// generated route for
/// [_i16.PremiumPage]
class PremiumRoute extends _i23.PageRouteInfo<PremiumRouteArgs> {
  PremiumRoute({
    _i24.Key? key,
    String source = 'link',
    List<_i23.PageRouteInfo>? children,
  }) : super(
         PremiumRoute.name,
         args: PremiumRouteArgs(key: key, source: source),
         initialChildren: children,
       );

  static const String name = 'PremiumRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PremiumRouteArgs>(
        orElse: () => const PremiumRouteArgs(),
      );
      return _i16.PremiumPage(key: args.key, source: args.source);
    },
  );
}

class PremiumRouteArgs {
  const PremiumRouteArgs({this.key, this.source = 'link'});

  final _i24.Key? key;

  final String source;

  @override
  String toString() {
    return 'PremiumRouteArgs{key: $key, source: $source}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PremiumRouteArgs) return false;
    return key == other.key && source == other.source;
  }

  @override
  int get hashCode => key.hashCode ^ source.hashCode;
}

/// generated route for
/// [_i17.RecipeImportPage]
class RecipeImportRoute extends _i23.PageRouteInfo<RecipeImportRouteArgs> {
  RecipeImportRoute({
    _i24.Key? key,
    required String lid,
    String? fid,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         RecipeImportRoute.name,
         args: RecipeImportRouteArgs(key: key, lid: lid, fid: fid),
         initialChildren: children,
       );

  static const String name = 'RecipeImportRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<RecipeImportRouteArgs>();
      return _i17.RecipeImportPage(key: args.key, lid: args.lid, fid: args.fid);
    },
  );
}

class RecipeImportRouteArgs {
  const RecipeImportRouteArgs({this.key, required this.lid, this.fid});

  final _i24.Key? key;

  final String lid;

  final String? fid;

  @override
  String toString() {
    return 'RecipeImportRouteArgs{key: $key, lid: $lid, fid: $fid}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RecipeImportRouteArgs) return false;
    return key == other.key && lid == other.lid && fid == other.fid;
  }

  @override
  int get hashCode => key.hashCode ^ lid.hashCode ^ fid.hashCode;
}

/// generated route for
/// [_i18.SettingsPage]
class SettingsRoute extends _i23.PageRouteInfo<void> {
  const SettingsRoute({List<_i23.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i18.SettingsPage();
    },
  );
}

/// generated route for
/// [_i19.ShopModePage]
class ShopModeRoute extends _i23.PageRouteInfo<ShopModeRouteArgs> {
  ShopModeRoute({
    _i24.Key? key,
    required _i29.ListStore store,
    List<_i23.PageRouteInfo>? children,
  }) : super(
         ShopModeRoute.name,
         args: ShopModeRouteArgs(key: key, store: store),
         initialChildren: children,
       );

  static const String name = 'ShopModeRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ShopModeRouteArgs>();
      return _i19.ShopModePage(key: args.key, store: args.store);
    },
  );
}

class ShopModeRouteArgs {
  const ShopModeRouteArgs({this.key, required this.store});

  final _i24.Key? key;

  final _i29.ListStore store;

  @override
  String toString() {
    return 'ShopModeRouteArgs{key: $key, store: $store}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShopModeRouteArgs) return false;
    return key == other.key && store == other.store;
  }

  @override
  int get hashCode => key.hashCode ^ store.hashCode;
}

/// generated route for
/// [_i20.SplashPage]
class SplashRoute extends _i23.PageRouteInfo<void> {
  const SplashRoute({List<_i23.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i20.SplashPage();
    },
  );
}

/// generated route for
/// [_i21.UserCreateProfilePage]
class UserCreateProfileRoute
    extends _i23.PageRouteInfo<UserCreateProfileRouteArgs> {
  UserCreateProfileRoute({
    _i24.Key? key,
    bool isUpdating = false,
    String initialName = '',
    List<_i23.PageRouteInfo>? children,
  }) : super(
         UserCreateProfileRoute.name,
         args: UserCreateProfileRouteArgs(
           key: key,
           isUpdating: isUpdating,
           initialName: initialName,
         ),
         initialChildren: children,
       );

  static const String name = 'UserCreateProfileRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<UserCreateProfileRouteArgs>(
        orElse: () => const UserCreateProfileRouteArgs(),
      );
      return _i21.UserCreateProfilePage(
        key: args.key,
        isUpdating: args.isUpdating,
        initialName: args.initialName,
      );
    },
  );
}

class UserCreateProfileRouteArgs {
  const UserCreateProfileRouteArgs({
    this.key,
    this.isUpdating = false,
    this.initialName = '',
  });

  final _i24.Key? key;

  final bool isUpdating;

  final String initialName;

  @override
  String toString() {
    return 'UserCreateProfileRouteArgs{key: $key, isUpdating: $isUpdating, initialName: $initialName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! UserCreateProfileRouteArgs) return false;
    return key == other.key &&
        isUpdating == other.isUpdating &&
        initialName == other.initialName;
  }

  @override
  int get hashCode => key.hashCode ^ isUpdating.hashCode ^ initialName.hashCode;
}

/// generated route for
/// [_i22.WeekMenuPage]
class WeekMenuRoute extends _i23.PageRouteInfo<void> {
  const WeekMenuRoute({List<_i23.PageRouteInfo>? children})
    : super(WeekMenuRoute.name, initialChildren: children);

  static const String name = 'WeekMenuRoute';

  static _i23.PageInfo page = _i23.PageInfo(
    name,
    builder: (data) {
      return const _i22.WeekMenuPage();
    },
  );
}
