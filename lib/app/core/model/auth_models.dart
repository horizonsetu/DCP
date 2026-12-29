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
