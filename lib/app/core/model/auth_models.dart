/// Result of POST /auth/otp/send.
///
/// 200 → `{"message": "OTP sent", "phone": "98…", "resend_in": 30, "expires_in": 300}`
/// Error → [ok] false and [message] from the server (or a generic one).
class OtpSendResult {
  const OtpSendResult({
    required this.ok,
    required this.message,
    this.resendIn = defaultResendIn,
    this.expiresIn = 300,
  });

  /// Wait before "Resend code" when the server doesn't say.
  static const defaultResendIn = 30;

  final bool ok;
  final String message;

  /// Seconds before the user may ask for a new code.
  final int resendIn;

  /// Seconds the code stays valid.
  final int expiresIn;

  factory OtpSendResult.fromJson(Map json) => OtpSendResult(
        ok: true,
        message: json['message']?.toString() ?? 'OTP sent',
        resendIn: _int(json['resend_in']) ?? defaultResendIn,
        expiresIn: _int(json['expires_in']) ?? 300,
      );

  static int? _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v');
}

/// `user` in the verify-OTP response.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.avatar,
  });
  final int id;
  final String name;
  final String phone;
  final String email;
  final String? avatar; // image URL, or null

  factory AuthUser.fromJson(Map json) => AuthUser(
        id: OtpSendResult._int(json['id']) ?? 0,
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        avatar: (json['avatar']?.toString().isEmpty ?? true)
            ? null
            : json['avatar'].toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'avatar': avatar,
      };
}

/// Result of POST /auth/otp/verify.
///
/// 200 → `{"registered": true, "token": "3|…", "role": "customer",
///         "user": {"id": 8, "name": "…", "phone": "…", "email": "…", "avatar": null}}`
/// Error (e.g. wrong / expired code) → [ok] false and the server's [message].
class OtpVerifyResult {
  const OtpVerifyResult({
    required this.ok,
    this.message = '',
    this.registered = false,
    this.token = '',
    this.role = '',
    this.user,
  });

  final bool ok;
  final String message;

  /// false → new number: the profile (customer) or shop sign-up (partner)
  /// still has to be filled in.
  final bool registered;

  /// Bearer token for the next API calls (Laravel Sanctum style "3|…").
  final String token;
  final String role;
  final AuthUser? user;

  factory OtpVerifyResult.fromJson(Map json) => OtpVerifyResult(
        ok: true,
        message: json['message']?.toString() ?? '',
        registered: json['registered'] == true,
        token: json['token']?.toString() ?? '',
        role: json['role']?.toString() ?? '',
        user: json['user'] is Map ? AuthUser.fromJson(json['user']) : null,
      );
}
