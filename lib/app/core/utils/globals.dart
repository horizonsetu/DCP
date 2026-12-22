library;

/// App-wide mutable flags, same idea as `globals.dart` in sp-flutter-new.
/// Import as: `import 'package:dryclean_pe_customer/app/core/utils/globals.dart' as globals;`

bool isNavFromLink = false;
String navFromDeepLinkUrl = '';
String appSource = '';
bool isAppUserDetailsApiCalled = false;
bool profileNeedsRefresh = false;
