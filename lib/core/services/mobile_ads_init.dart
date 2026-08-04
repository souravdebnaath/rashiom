import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../debug/ad_debug_log.dart';

/// Ensures the Mobile Ads SDK is initialized once before any ad request.
class MobileAdsInit {
  MobileAdsInit._();

  static Future<void>? _future;
  static bool _loggedInit = false;

  static Future<void> ensureInitialized() {
    // #region agent log
    AdDebugLog.log(
      hypothesisId: 'H1',
      location: 'mobile_ads_init.dart:ensureInitialized',
      message: 'mobile_ads_init_called',
      data: {'alreadyStarted': _future != null},
    );
    // #endregion
    _future ??= MobileAds.instance.initialize().then((status) {
      if (!_loggedInit) {
        _loggedInit = true;
        // #region agent log
        AdDebugLog.log(
          hypothesisId: 'H1',
          location: 'mobile_ads_init.dart:initialized',
          message: 'mobile_ads_init_complete',
          data: {
            'adapterCount': status.adapterStatuses.length,
            'adapters': status.adapterStatuses.keys.toList(),
          },
        );
        // #endregion
      }
      return status;
    });
    return _future!;
  }
}
