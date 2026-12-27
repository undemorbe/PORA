// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SocialProvidersModel _$SocialProvidersModelFromJson(
  Map<String, dynamic> json,
) => SocialProvidersModel(
  providers:
      (json['providers'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      [],
);

SocialStartModel _$SocialStartModelFromJson(Map<String, dynamic> json) =>
    SocialStartModel(
      secret: json['secret'] as String,
      url: json['url'] as String,
      expiresIn: (json['expires-in'] as num).toInt(),
    );
