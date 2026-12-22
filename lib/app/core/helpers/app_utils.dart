import 'package:cache_manager/cache_manager.dart';
import 'package:dryclean_pe_customer/app/core/constants/cache_preference_constants.dart';

class AppUtils {
  /// Clears cached API data (not the auth token).
  void deleteCacheOfApp() {
    try {
      DeleteCache.deleteKey(CachePreferenceConstants.userData);
      DeleteCache.deleteKey(CachePreferenceConstants.user_info_detail);
      DeleteCache.deleteKey(CachePreferenceConstants.info_user);
    } catch (_) {}
  }
}
