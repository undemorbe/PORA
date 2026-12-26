// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanDetailsModel _$PlanDetailsModelFromJson(Map<String, dynamic> json) =>
    PlanDetailsModel(
      code: json['code'] as String,
      name: json['name'] as String,
      playIds: (json['play-ids'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      aiRequests: (json['ai-requests'] as num).toInt(),
      weekMenu: json['week-menu'] as bool? ?? true,
      insights: json['insights'] as bool? ?? true,
      members: (json['members'] as num?)?.toInt() ?? 1,
    );

PlanDetailsListModel _$PlanDetailsListModelFromJson(
  Map<String, dynamic> json,
) => PlanDetailsListModel(
  plans: (json['plans'] as List<dynamic>)
      .map((e) => PlanDetailsModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);
