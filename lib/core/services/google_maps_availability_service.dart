import 'package:app_test/core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:universal_html/html.dart' as html;

/// Turns Google Maps on for the tracking maps when this build has a Maps key, so nobody has to
/// remember `--dart-define=GOOGLE_MAPS_ENABLED=true` (the define still forces it on).
///
/// - iOS / Android: asks the native side (`hasMapsKey` on `com.rightminddev.rmemp/secure`), which
///   reads `GMSApiKey` from Info.plist / `com.google.android.geo.API_KEY` from the manifest. Both
///   come from `MAPS_API_KEY` (ios/Flutter/Maps.xcconfig, android/local.properties).
/// - Web: the Maps script tag in web/index.html is present and has a real key.
///
/// Without a key the maps keep the drawn fallback, so a build with no key never shows a blank map.
abstract class GoogleMapsAvailabilityService {
  static const MethodChannel _channel = MethodChannel('com.rightminddev.rmemp/secure');

  static Future<void> init() async {
    if (AppConstants.googleMapsEnabled) return;
    try {
      if (kIsWeb) {
        final script = html.document.querySelector('script[src*="maps.googleapis.com/maps/api/js"]');
        final src = script?.getAttribute('src') ?? '';
        AppConstants.googleMapsEnabled = src.contains('key=AIza');
        return;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android) {
        final hasKey = await _channel.invokeMethod<bool>('hasMapsKey');
        AppConstants.googleMapsEnabled = hasKey == true;
      }
    } catch (e) {
      // Old native code without the method, or no DOM: keep the drawn map.
      debugPrint('GoogleMapsAvailabilityService: $e');
    }
  }
}
