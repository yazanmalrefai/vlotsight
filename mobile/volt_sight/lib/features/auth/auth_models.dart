import '../../core/json.dart';

class UserProfile {
  final int userId;
  final String fullName, email, mobile, language, role;
  final DateTime consentAt;

  UserProfile({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.language,
    required this.role,
    required this.consentAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        userId: asInt(j['userId']),
        fullName: j['fullName'] as String,
        email: j['email'] as String,
        mobile: j['mobile'] as String,
        language: j['language'] as String,
        role: j['role'] as String,
        consentAt: asTime(j['consentAt']),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'fullName': fullName,
        'email': email,
        'mobile': mobile,
        'language': language,
        'role': role,
        'consentAt': consentAt.toIso8601String(),
      };

  bool get isAdmin => role == 'ADMIN';

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;
}

class AuthResponse {
  final String accessToken;
  final DateTime expiresAt;
  final UserProfile user;

  AuthResponse(this.accessToken, this.expiresAt, this.user);

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
      j['accessToken'] as String, asTime(j['expiresAt']), UserProfile.fromJson(j['user']));
}
