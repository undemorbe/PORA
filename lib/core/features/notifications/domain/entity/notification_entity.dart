import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  final String id;
  final String? title;
  final String? body;
  final Map<String, dynamic> data;
  final DateTime receivedAt;
  final bool unread;
  final String? deeplink;
  final String? actionLabel;
  final bool fromServer;

  const NotificationEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.receivedAt,
    required this.unread,
    this.deeplink,
    this.actionLabel,
    this.fromServer = false,
  });

  String? get effectiveDeeplink {
    final direct = deeplink?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final fromData = data['deeplink']?.toString().trim();
    if (fromData != null && fromData.isNotEmpty) return fromData;
    return null;
  }

  NotificationEntity copyWith({
    String? id,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    DateTime? receivedAt,
    bool? unread,
    String? deeplink,
    String? actionLabel,
    bool? fromServer,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      receivedAt: receivedAt ?? this.receivedAt,
      unread: unread ?? this.unread,
      deeplink: deeplink ?? this.deeplink,
      actionLabel: actionLabel ?? this.actionLabel,
      fromServer: fromServer ?? this.fromServer,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'data': data,
    'receivedAt': receivedAt.toIso8601String(),
    'unread': unread,
    if (deeplink != null && deeplink!.isNotEmpty) 'deeplink': deeplink,
    if (actionLabel != null && actionLabel!.isNotEmpty)
      'actionLabel': actionLabel,
    if (fromServer) 'fromServer': fromServer,
  };

  factory NotificationEntity.fromJson(Map<String, dynamic> json) =>
      NotificationEntity(
        id: json['id'] as String,
        title: json['title'] as String?,
        body: json['body'] as String?,
        data: (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
        receivedAt:
            DateTime.tryParse(json['receivedAt'] as String? ?? '') ??
            DateTime.now(),
        unread: (json['unread'] as bool?) ?? true,
        deeplink: json['deeplink'] as String?,
        actionLabel: json['actionLabel'] as String?,
        fromServer: (json['fromServer'] as bool?) ?? false,
      );

  factory NotificationEntity.fromServerJson(Map<String, dynamic> json) {
    final deeplink = (json['deeplink'] as String?)?.trim();
    final actionLabel = (json['action-label'] as String?)?.trim();
    return NotificationEntity(
      id: json['id'] as String,
      title: json['title'] as String?,
      body: json['body'] as String?,
      data: deeplink != null && deeplink.isNotEmpty
          ? {'deeplink': deeplink}
          : const {},
      receivedAt:
          DateTime.tryParse(json['created-at'] as String? ?? '') ??
          DateTime.now(),
      unread: !((json['read'] as bool?) ?? false),
      deeplink: deeplink,
      actionLabel: actionLabel,
      fromServer: true,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    data,
    receivedAt,
    unread,
    deeplink,
    actionLabel,
    fromServer,
  ];
}
