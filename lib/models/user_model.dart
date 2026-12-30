import 'dart:convert';

class UserModel {
  final String name;
  final String emailOrPhone;
  final String password;
  final bool isGoogleUser;

  const UserModel({
    required this.name,
    required this.emailOrPhone,
    this.password = '',
    this.isGoogleUser = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'emailOrPhone': emailOrPhone,
      'password': password,
      'isGoogleUser': isGoogleUser,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name'] ?? 'Creator',
      emailOrPhone: map['emailOrPhone'] ?? '',
      password: map['password'] ?? '',
      isGoogleUser: map['isGoogleUser'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
