import 'package:equatable/equatable.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/internal/analytics/usage/usage_summary.dart';

/// Действие с товаром в нашем общем списке.
class FriendAction extends Equatable {
  const FriendAction({
    required this.bought,
    required this.itemName,
    required this.listName,
    required this.createdAt,
  });

  factory FriendAction.fromJson(Map<String, dynamic> json) => FriendAction(
    bought: json['kind'] == 'bought',
    itemName: json['item-name'] as String? ?? '',
    listName: json['list-name'] as String? ?? '',
    createdAt: DateTime.parse(json['created-at'] as String).toLocal(),
  );

  /// `false` — добавил в список.
  final bool bought;
  final String itemName;
  final String listName;
  final DateTime createdAt;

  @override
  List<Object?> get props => [bought, itemName, listName, createdAt];
}

/// Как часто человек добавляет и покупает за период.
class FriendActivity extends Equatable {
  const FriendActivity({
    required this.user,
    required this.sharedOnly,
    required this.added,
    required this.bought,
    this.days = const [],
    this.recent = const [],
  });

  factory FriendActivity.fromJson(Map<String, dynamic> json) => FriendActivity(
    user: FriendUser.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
    sharedOnly: json['scope'] != 'all',
    added: json['added'] as int? ?? 0,
    bought: json['bought'] as int? ?? 0,
    days: [
      for (final d in json['days'] as List<dynamic>)
        _day(Map<String, dynamic>.from(d as Map)),
    ],
    recent: [
      for (final r in json['recent'] as List<dynamic>)
        FriendAction.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
  );

  static ActivityPoint _day(Map<String, dynamic> json) {
    final added = json['added'] as int? ?? 0;
    final bought = json['bought'] as int? ?? 0;
    return ActivityPoint(
      start: DateTime.parse(json['date'] as String),
      added: added,
      bought: bought,
      active: added + bought > 0,
    );
  }

  final FriendUser user;

  /// Посчитаны только наши общие списки.
  final bool sharedOnly;
  final int added;
  final int bought;
  final List<ActivityPoint> days;
  final List<FriendAction> recent;

  int get activeDays => days.where((d) => d.active).length;

  /// Столбики графика: длинный период — по неделям.
  List<ActivityPoint> get series =>
      days.length > 31 ? weeklyPoints(days) : days;

  @override
  List<Object?> get props => [user, sharedOnly, added, bought, recent];
}
