import 'package:json_annotation/json_annotation.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
part 'social_auth_models.g.dart';

@JsonSerializable(createToJson: false)
class SocialProvidersModel {
  const SocialProvidersModel({required this.providers});

  @JsonKey(defaultValue: <String>[])
  final List<String> providers;

  factory SocialProvidersModel.fromJson(Map<String, dynamic> json) =>
      _$SocialProvidersModelFromJson(json);

  /// Незнакомые способы новых версий сервера пропускаются.
  List<SocialProvider> toEntities() => [
    for (final wire in providers) ?SocialProvider.fromWire(wire),
  ];
}

@JsonSerializable(createToJson: false)
class SocialStartModel extends SocialStart {
  const SocialStartModel({
    required super.secret,
    required super.url,
    @JsonKey(name: 'expires-in') required super.expiresIn,
  });

  factory SocialStartModel.fromJson(Map<String, dynamic> json) =>
      _$SocialStartModelFromJson(json);
}
