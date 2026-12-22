class AppConstants {
  static const deviceTokenPlaceholder = '00000000000000000000000000000';
  static const CHECK_INTERNET_CONNECTION = 'Please check internet connection.';
  static const NETWORK = 'network';
  static const EXCEPTION = 'exception';
  static const SOMETHING_WENT_WRONG_API =
      'Something went wrong, please try again..';
  static const SOMETHING_WENT_WRONG = 'Something went wrong, please try again.';
  static const STATUS_ERROR = 'status error';
  static const CREATED = 'created';
  static const FAIL = 'fail';
  static const UPDATE = 'update';
  static const YES = 'yes';
  static const NO = 'no';

  /// Body-level success code: the API returns HTTP 200 with
  /// `{"statusCode": "200", "message": "...", "response": ...}`.
  static const SUCCESS_CODE = '200';

  /// Body-level codes that mean "session expired / token invalid".
  /// The interceptor clears the token and goes to login.
  /// (Same codes as sp-flutter-new; change them if the DCP backend differs.)
  static const SESSION_EXPIRED_CODES = ['1007', '1008', '1009'];

  // Help & support (DryClean Pe customer support).
  static const SUPPORT_PHONE = '+919898909090';
  static const SUPPORT_PHONE_TEXT = '+91 98989 09090';
  static const SUPPORT_WHATSAPP = '919898909090'; // wa.me format, no +
  static const SUPPORT_EMAIL = 'help@horizonsetu.com';
}
