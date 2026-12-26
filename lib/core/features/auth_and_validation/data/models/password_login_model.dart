import 'package:json_annotation/json_annotation.dart';
part 'password_login_model.g.dart';

@JsonSerializable(createToJson: false)
class PasswordLoginModel {
  const PasswordLoginModel({required this.login});

  @JsonKey(defaultValue: '')
  final String login;

  factory PasswordLoginModel.fromJson(Map<String, dynamic> json) =>
      _$PasswordLoginModelFromJson(json);
}
