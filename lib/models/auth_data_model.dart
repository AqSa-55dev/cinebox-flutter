import 'user_model.dart';

class AuthDataModel {
  final String token;
  final UserModel? user;

  const AuthDataModel({required this.token, this.user});

  factory AuthDataModel.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    return AuthDataModel(
      token: (json['token'] ?? json['accessToken'] ?? '').toString(),
      user: rawUser is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(rawUser))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        if (user != null) 'user': user!.toJson(),
      };
}
