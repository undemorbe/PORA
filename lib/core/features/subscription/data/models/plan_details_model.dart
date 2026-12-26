import 'package:json_annotation/json_annotation.dart';
import 'package:pora/core/features/subscription/domain/entity/plan_details.dart';

part 'plan_details_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.kebab, createToJson: false)
class PlanDetailsModel extends PlanDetails {
  const PlanDetailsModel({
    required super.code,
    required super.name,
    required super.playIds,
    required super.aiRequests,
    super.weekMenu = true,
    super.insights = true,
    super.members = 1,
  });

  factory PlanDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$PlanDetailsModelFromJson(json);
}

/// Ответ `GET /subscription/plans`: тарифы от дешёвого к дорогому.
@JsonSerializable(fieldRename: FieldRename.kebab, createToJson: false)
class PlanDetailsListModel {
  const PlanDetailsListModel({required this.plans});

  factory PlanDetailsListModel.fromJson(Map<String, dynamic> json) =>
      _$PlanDetailsListModelFromJson(json);

  final List<PlanDetailsModel> plans;
}
