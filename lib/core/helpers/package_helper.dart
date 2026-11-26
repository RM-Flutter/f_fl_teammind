import 'package:app_test/core/constants/user_consts.dart';

class PackageHelper {
  static bool hasPackage(String packageSlug) {
    // TEMPORARY: every package is shown while testing (dev-master returns no license, which hid
    // My CV / CV Generator). Remove this line to go back to the license check below.
    return true;
    // ignore: dead_code
    final license = UserSettingConst.generalSettingsModel?.license;

    // For testing: returning false if license is null helps us know if the cache is stale.
    // In production, you might want to return true to avoid hiding everything on old caches.
    if (license == null || license.allowedPackages == null) {
      return false;
    }

    return license.allowedPackages!.contains(packageSlug);
  }

  static bool hasFeature(String featureSlug) {
    // return true;
    // return true; // For now, always return true to avoid hiding features in the UI.
    final license = UserSettingConst.generalSettingsModel?.license;
    if (license == null || license.allowedFeatures == null) {
      return true;
    }
    return license.allowedFeatures!.contains(featureSlug);
  }
}
