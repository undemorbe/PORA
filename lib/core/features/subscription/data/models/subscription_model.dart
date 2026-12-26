import 'package:json_annotation/json_annotation.dart';
import 'package:pora/core/features/subscription/domain/entity/subscription.dart';

part 'subscription_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.kebab)
class SubscriptionModel extends SubscriptionEntity {
  const SubscriptionModel({
    required super.premium,
    required super.state,
    required super.autoRenewing,
    required super.listsUsed,
    required super.billingAccountId,
    super.provider,
    super.productId,
    super.expiresAt,
    super.listsLimit,
    super.plan,
    super.planName,
    super.weekMenu = true,
    super.insights = true,
    super.shared = false,
    super.aiBudgetLeft,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionModelFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionModelToJson(this);
}
