import 'package:equatable/equatable.dart';

Map<String, dynamic> _map(Object? v) => Map<String, dynamic>.from(v! as Map);

List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) parse) => [
  if (v is List)
    for (final e in v) parse(_map(e)),
];

DateTime? _time(Object? v) => v is String ? DateTime.tryParse(v) : null;

/// Человек, которого видно в друзьях. Имя может быть пустым: его ещё не
/// вписали в профиль.
class FriendUser extends Equatable {
  const FriendUser({
    required this.id,
    required this.name,
    this.surname = '',
    this.imageUrl,
  });

  factory FriendUser.fromJson(Map<String, dynamic> json) => FriendUser(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    surname: json['surname'] as String? ?? '',
    imageUrl: json['image-url'] as String?,
  );

  final String id;
  final String name;
  final String surname;
  final String? imageUrl;

  String get fullName => '$name $surname'.trim();

  @override
  List<Object?> get props => [id, name, surname, imageUrl];
}

/// Друг и сколько он сделал за последние 7 дней.
class Friend extends Equatable {
  const Friend({
    required this.user,
    this.weekAdded = 0,
    this.weekBought = 0,
    this.lastActiveAt,
    this.invitedFamilyIds = const [],
  });

  factory Friend.fromJson(Map<String, dynamic> json) => Friend(
    user: FriendUser.fromJson(_map(json['user'])),
    weekAdded: json['week-added'] as int? ?? 0,
    weekBought: json['week-bought'] as int? ?? 0,
    lastActiveAt: _time(json['last-active-at']),
    invitedFamilyIds: [
      if (json['invited-family-ids'] case final List<dynamic> ids)
        for (final id in ids) id as String,
    ],
  );

  final FriendUser user;
  final int weekAdded;
  final int weekBought;
  final DateTime? lastActiveAt;

  /// Списки, куда я его уже позвал и он ещё не ответил.
  final List<String> invitedFamilyIds;

  @override
  List<Object?> get props => [
    user,
    weekAdded,
    weekBought,
    lastActiveAt,
    invitedFamilyIds,
  ];
}

/// Заявка в друзья, своя или чужая. [user] — всегда другой человек.
class FriendRequest extends Equatable {
  const FriendRequest({required this.id, required this.user});

  factory FriendRequest.fromJson(Map<String, dynamic> json) => FriendRequest(
    id: json['id'] as String,
    user: FriendUser.fromJson(_map(json['user'])),
  );

  final String id;
  final FriendUser user;

  @override
  List<Object?> get props => [id, user];
}

/// Приглашение от друга в его общий список.
class ListInvitation extends Equatable {
  const ListInvitation({
    required this.id,
    required this.listName,
    required this.inviter,
  });

  factory ListInvitation.fromJson(Map<String, dynamic> json) => ListInvitation(
    id: json['id'] as String,
    listName: json['family-name'] as String? ?? '',
    inviter: FriendUser.fromJson(_map(json['inviter'])),
  );

  final String id;
  final String listName;
  final FriendUser inviter;

  @override
  List<Object?> get props => [id, listName, inviter];
}

/// Всё, что показывает экран друзей.
class FriendsOverview extends Equatable {
  const FriendsOverview({
    required this.code,
    this.shareActivity = true,
    this.friends = const [],
    this.incoming = const [],
    this.outgoing = const [],
    this.suggestions = const [],
    this.invitations = const [],
  });

  factory FriendsOverview.fromJson(Map<String, dynamic> json) =>
      FriendsOverview(
        code: json['code'] as String,
        shareActivity: json['share-activity'] as bool? ?? true,
        friends: _list(json['friends'], Friend.fromJson),
        incoming: _list(json['incoming'], FriendRequest.fromJson),
        outgoing: _list(json['outgoing'], FriendRequest.fromJson),
        suggestions: _list(json['suggestions'], FriendUser.fromJson),
        invitations: _list(json['invitations'], ListInvitation.fromJson),
      );

  /// Код, по которому меня добавляют в друзья.
  final String code;

  /// Друзья видят, сколько я добавляю и покупаю.
  final bool shareActivity;
  final List<Friend> friends;
  final List<FriendRequest> incoming;
  final List<FriendRequest> outgoing;

  /// Люди из общих списков, которых ещё нет в друзьях.
  final List<FriendUser> suggestions;
  final List<ListInvitation> invitations;

  /// Сколько людей ждут моего ответа.
  int get waiting => incoming.length + invitations.length;

  Friend? friend(String userId) =>
      friends.where((f) => f.user.id == userId).firstOrNull;

  @override
  List<Object?> get props => [
    code,
    shareActivity,
    friends,
    incoming,
    outgoing,
    suggestions,
    invitations,
  ];
}
