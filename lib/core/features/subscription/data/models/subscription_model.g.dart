// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionModel _$SubscriptionModelFromJson(Map<String, dynamic> json) =>
    SubscriptionModel(
      premium: json['premium'] as bool,
      state: json['state'] as String,
      autoRenewing: json['auto-renewing'] as bool,
      listsUsed: (json['lists-used'] as num).toInt(),
      billingAccountId: json['billing-account-id'] as String,
      provider: json['provider'] as String?,
      productId: json['product-id'] as String?,
      expiresAt: json['expires-at'] == null
          ? null
          : DateTime.parse(json['expires-at'] as String),
      listsLimit: (json['lists-limit'] as num?)?.toInt(),
      planName: json['plan-name'] as String?,
      aiBudgetLeft: (json['ai-budget-left'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SubscriptionModelToJson(SubscriptionModel instance) =>
    <String, dynamic>{
      'premium': instance.premium,
      'state': instance.state,
      'auto-renewing': instance.autoRenewing,
      'provider': instance.provider,
      'product-id': instance.productId,
      'expires-at': instance.expiresAt?.toIso8601String(),
      'lists-used': instance.listsUsed,
      'lists-limit': instance.listsLimit,
      'plan-name': instance.planName,
      'ai-budget-left': instance.aiBudgetLeft,
      'billing-account-id': instance.billingAccountId,
    };
