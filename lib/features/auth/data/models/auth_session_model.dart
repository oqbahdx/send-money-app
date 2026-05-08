import '../../domain/entities/auth_session_entity.dart';
import 'user_model.dart';

class AuthSessionModel extends AuthSessionEntity {
  const AuthSessionModel({
    required super.token,
    required super.refreshToken,
    required super.user,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];

    final user = rawUser is Map<String, dynamic>
        ? UserModel.fromJson(rawUser)
        : UserModel.fromJson(json);

    return AuthSessionModel(
      token: (json['token'] ?? json['accessToken'] ?? '').toString(),
      refreshToken: (json['refreshToken'] ?? '').toString(),
      user: user,
    );
  }
}
