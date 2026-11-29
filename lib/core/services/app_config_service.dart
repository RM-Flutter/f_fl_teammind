import 'package:app_test/core/services/proxy_actions_service.dart';
import 'package:app_test/core/services/notification_service/check_in_scheduler.dart';
import 'package:app_test/core/services/location_tracking/location_tracking_service.dart';
import 'package:app_test/core/constants/app_colors.dart';
import 'dart:async';
import 'dart:convert';
import 'package:app_test/core/services/talker_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/models/device_information.model.dart';
import 'package:app_test/core/models/settings/app_settings_model.dart';
import 'package:app_test/core/models/settings/general_settings.model.dart';
import 'package:app_test/core/models/settings/user_settings.model.dart';
import 'package:app_test/core/models/settings/user_settings_2.model.dart';
import '../constants/user_consts.dart';
import '../routing/app_router.dart';
import 'alert_service/alerts_service.dart';
import 'backend_services/api_service/dio_api_service/dio.dart';
import 'backend_services/api_service/dio_api_service/shared.dart';
import 'domain_selection_service.dart';
import 'settings_service.dart';

class AppConfigService extends ChangeNotifier {
  AppConfigService() {
    _initializeConnectionListener();
    // لا نستدعي init() هنا — يتم استدعاؤه وانتظاره في main() فقط لتجنب race
    // حيث كان يفتح اللوجين أحياناً رغم وجود token لأن القراءة تحدث قبل اكتمال التهيئة
  }

  bool isConnected = true;
  bool isInitialized = false;
  bool hasCompletedSplash = false;

  StreamSubscription<InternetConnectionStatus>? _listener;

  void _initializeConnectionListener() {
    // في الويب، لا نستخدم InternetConnectionChecker لأنه يسبب refresh مستمر
    // نعتمد على ConnectionService بدلاً منه
    if (kIsWeb) {
      isConnected = true; // افتراض أن الويب متصل دائماً
      return;
    }
    _listener =
        InternetConnectionChecker.instance.onStatusChange.listen((status) {
      final connected = status == InternetConnectionStatus.connected;
      if (connected != isConnected) {
        isConnected = connected;
        // لا نستخدم notifyListeners هنا لأننا لا نريد refresh في GoRouter
        // ConnectionService يتولى ذلك
      }
    });
  }

  /// api url
  String? apiURL;

  /// api url to for checking on (refresh token && access token) expiration date.
  String? refreshTokenApiUrl;

  /// [OPTIONAL GLOBAL FLAG ] enable or disable checking for (refresh token && access token) before any request to backend server.
  bool? checkOnTokenExpiration;

  /// stream server url
  String? wsURL;

  /// is right to left
  bool isRTL = false;

  /// any keys here will not be cleared when user signout
  /// examples :- remember user credentials feature.
  List<String> dontClearKeys = [];

  SharedPreferences? _prefs;

  ///locale getter often used to get the current language and send it in the header of the request
  String get language => getValueString('language');

  ///locale setter
  set language(v) {
    if (_prefs == null) {
      init().then((_) => setValueString('language', v));
    } else {
      setValueString('language', v);
    }
    notifyListeners();
  }

  ///access token getter
  String get token => getValueString('token');

  /// setter method to set the access token status with optional parameter [notify] set it true if you wanna to notify all application and route system.
  Future<void> setToken(v, {bool? notify = false}) async {
    if (_prefs == null) {
      await init();
    }
    // Always use await to ensure token is saved before proceeding
    await setValueString('token', v);
    debugPrint(
        'Token saved: ${v != null && v.toString().isNotEmpty ? v.toString().substring(0, v.toString().length > 20 ? 20 : v.toString().length) + "..." : "empty"}');
    if (notify == true) {
      notifyListeners();
    }
  }

  /// setter method to set the current user status with optional parameter [notify] set it true if you wanna to notify all application and route system.
  Future<void> setIsLogin(bool v, {bool? notify = false}) async {
    if (_prefs == null) {
      await init().then((_) => setValueBool('is_login', v));
    } else {
      setValueBool('is_login', v);
    }
    if (notify == true) {
      notifyListeners();
    }
  }

  /// getter to get the current user login status
  bool get isLogin => getValueBool('is_login');

  /// getter to check if fingerprint should be blocked when developer mode is enabled
  /// Default: true (block fingerprint when developer mode is enabled)
  ///
  /// ═══════════════════════════════════════════════════════════════
  /// 📝 لتغيير هذه القيمة:
  ///
  /// 1. من الكود مباشرة (في أي مكان في التطبيق):
  ///    final appConfigService = Provider.of<AppConfigService>(context, listen: false);
  ///    await appConfigService.setBlockFingerprintOnDeveloperMode(false); // false = السماح بالبصمة مع Developer Mode
  ///
  /// 2. من SharedPreferences مباشرة:
  ///    final prefs = await SharedPreferences.getInstance();
  ///    await prefs.setBool('block_fingerprint_on_dev_mode', false);
  ///
  /// 3. القيمة الافتراضية يمكن تغييرها هنا في defaultValue:
  ///    bool get blockFingerprintOnDeveloperMode => getValueBool('block_fingerprint_on_dev_mode', defaultValue: false);
  /// ═══════════════════════════════════════════════════════════════
  bool get blockFingerprintOnDeveloperMode =>
      getValueBool('block_fingerprint_on_dev_mode', defaultValue: true);

  /// setter to control if fingerprint should be blocked when developer mode is enabled
  ///
  /// Usage:
  ///   await appConfigService.setBlockFingerprintOnDeveloperMode(false); // Allow fingerprint with Dev Mode
  ///   await appConfigService.setBlockFingerprintOnDeveloperMode(true);  // Block fingerprint with Dev Mode
  Future<void> setBlockFingerprintOnDeveloperMode(bool value,
      {bool? notify = false}) async {
    if (_prefs == null) {
      await init()
          .then((_) => setValueBool('block_fingerprint_on_dev_mode', value));
    } else {
      await setValueBool('block_fingerprint_on_dev_mode', value);
    }
    if (notify == true) {
      notifyListeners();
    }
  }

  /// Used When Login to set and notify listeners for token and authentication status
  Future<void> setAuthenticationStatusWithToken(
      {required bool isLogin, required String? token}) async {
    await setIsLogin(isLogin);
    await setToken(token, notify: true);
    debugPrint(
        '----- Authentication status set to $isLogin with token :- ${token?.substring(0, token.length > 20 ? 20 : token.length)}...');

    // Clear Dio headers to force refresh with new token
    try {
      if (DioHelper.dio != null) {
        // Remove old authorization header
        DioHelper.dio!.options.headers.remove('Authorization');
        debugPrint('Dio headers cleared, will be refreshed on next request');
      }
    } catch (e) {
      debugPrint('Error clearing Dio headers after login: $e');
    }

    notifyListeners();
  }

  /// refresh token getter
  String get refreshToken => getValueString('refreshToken');

  /// refresh token setter
  set refreshToken(v) {
    if (_prefs == null) {
      init().then((_) => setValueString('refreshToken', v));
    } else {
      setValueString('refreshToken', v);
    }
  }

  /// access token expire date getter
  int get accessTokenExpDate => getValueInt('accessTokenExpDate');

  /// access token expire date setter
  set accessTokenExpDate(v) {
    if (_prefs == null) {
      init().then((_) => setValueInt('accessTokenExpDate', v));
    } else {
      setValueInt('accessTokenExpDate', v);
    }
  }

  ///refresh token expire date getter
  int get refreshTokenExpDate => getValueInt('refreshTokenExpDate');

  ///refresh token expire date setter
  set refreshTokenExpDate(v) {
    if (_prefs == null) {
      init().then((_) => setValueInt('refreshTokenExpDate', v));
    } else {
      setValueInt('refreshTokenExpDate', v);
    }
  }

  // App General Settings [generalSettings - user_settings - user2_settings]

  /// getter used to get stored settings depends on the Settings SettingsType { generalSettings, userSettings, user2Settings }.
  AppSettingsModel? getSettings({required SettingsType type}) {
    switch (type) {
      case SettingsType.generalSettings:
        return GeneralSettingsModel.fromJson(_generalSettigns);
      case SettingsType.userSettings:
        return UserSettingsModel.fromJson(_userSettings);
      case SettingsType.user2Settings:
        return UserSettings2Model.fromJson(_user2Settings);
      default:
        return null;
    }
  }

  /// setter used to set settings to local storage depends on SettingsType { generalSettings, userSettings, user2Settings }.
  void setSettings(
      {required SettingsType type,
      required Map<String, dynamic>? data,
      Map<String, dynamic>? dataS1,
      Map<String, dynamic>? dataS2}) {
    switch (type) {
      case SettingsType.generalSettings || SettingsType.startupSettings:
        bool updated = false;
        if (data != null) {
          _generalSettigns = data;
          updated = true;
        }
        if (dataS1 != null) {
          _userSettings = dataS1;
          updated = true;
        }
        if (dataS2 != null) {
          _user2Settings = dataS2;
          updated = true;
        }
        if (updated) {
          print("Done S (partial or full)");
          notifyListeners();
        }
        return;
      case SettingsType.userSettings:
        if (dataS1 != null) {
          print("Done S1");
          _userSettings = dataS1;
          notifyListeners();
        }
        return;
      case SettingsType.user2Settings:
        if (dataS2 != null) {
          print("Done S2");
          _user2Settings = dataS2;
          notifyListeners();
        }
        return;
    }
  }

  /// [generalSettings] getter used to get stored general settings.
  Map<String, dynamic> get _generalSettigns => getValueMap('general_settings');

  /// [generalSettings] setter used to set general settings to local storage.
  set _generalSettigns(Map<String, dynamic> v) {
    if (_prefs == null) {
      init().then((_) => setValueMap('general_settings', v));
    } else {
      setValueMap('general_settings', v);
    }
  }

  /// [userSettings] getter used to get stored user settings.
  Map<String, dynamic> get _userSettings => getValueMap('user_settings');

  /// [userSettings] setter used to set user settings in local storage.
  set _userSettings(Map<String, dynamic> v) {
    if (_prefs == null) {
      init().then((_) => setValueMap('user_settings', v));
    } else {
      setValueMap('user_settings', v);
    }
  }

  /// [user2Settings] getter used to get stored user settings.
  Map<String, dynamic> get _user2Settings => getValueMap('user2_settings');

  /// [user2Settings] setter used to set user settings in local storage.
  set _user2Settings(Map<String, dynamic> v) {
    if (_prefs == null) {
      init().then((_) => setValueMap('user2_settings', v));
    } else {
      setValueMap('user2_settings', v);
    }
  }

  /// [ProtectionDate] getter used with screen protection and local authentication services.
  String get protectionDate => getValueString('protection_date');

  /// [ProtectionDate] setter used with screen protection and local authentication services.
  set protectionDate(String v) {
    if (_prefs == null) {
      init().then((_) => setValueString('protection_date', v));
    } else {
      setValueString('protection_date', v);
    }
  }

  /// [recordPath] getter used to get the path of the record.
  String get recordPath => getValueString('record_path');

  /// [recordPath] setter used to set the path of the record.
  set recordPath(String v) {
    if (_prefs == null) {
      init().then((_) => setValueString('record_path', v));
    } else {
      setValueString('record_path', v);
    }
  }

  // packages information section

  /// [AppName] getter
  String get appName => getValueString('appName');

  /// [AppName] setter
  set appName(String v) {
    if (_prefs == null) {
      init().then((_) => setValueString('appName', v));
    } else {
      setValueString('appName', v);
    }
  }

  /// [packageName] getter
  String get packageName => getValueString('packageName');

  /// [packageName] setter
  set packageName(String v) {
    if (_prefs == null) {
      init().then((_) => setValueString('packageName', v));
    } else {
      setValueString('packageName', v);
    }
  }

  /// [appVersion] getter
  String get appVersion => getValueString('appVersion');

  /// [appVersion] setter
  set appVersion(String v) {
    if (_prefs == null) {
      init().then((_) => setValueString('appVersion', v));
    } else {
      setValueString('appVersion', v);
    }
  }

  /// [buildNumber] getter
  String get buildNumber => getValueString('buildNumber');

  /// [buildNumber] setter
  set buildNumber(String v) {
    if (_prefs == null) {
      init().then((_) => setValueString('buildNumber', v));
    } else {
      setValueString('buildNumber', v);
    }
  }

  /// [DeviceInformationMap] getter
  DeviceInfo get deviceInformation =>
      DeviceInfo.fromMap(getValueMap('DeviceInformationMap'));

  /// [DeviceInfo] setter
  set deviceInformation(DeviceInfo v) {
    if (_prefs == null) {
      init().then((_) => setValueMap('DeviceInformationMap', v.toMap()));
    } else {
      setValueMap('DeviceInformationMap', v.toMap());
    }
  }

  /// initlize the config service
  /// you must call before calling any other function
  Future<void> init() async {
    try {
      if (_prefs != null) return;
      _prefs = await SharedPreferences.getInstance();
      isInitialized = true;
      notifyListeners();
      debugPrint('--------- Config Service is Initialized Successfully ✔️');
      return;
    } catch (err, t) {
      debugPrint(
          '--------- Failed to initialize Config Service ❌ \n error ${err.toString()} - in Line :- ${t.toString()}');
    }
    return;
  }

  /// remove all local config values
  /// remove all local config values
  Future<bool> resetConfig() async {
    try {
      if (_prefs == null) return false;

      // Fetch all keys from shared preferences
      var keys = _prefs!.getKeys();
      var result = true;

      for (var key in keys) {
        // Skip the "dateWatchScreen" key
        if (key != "dateWatchScreen") {
          var r = await _prefs!.remove(key);
          if (!r) result = false;
        }
      }

      return result;
    } catch (e, stack) {
      TalkerLoggerService.error("Error in resetConfig", e, stack);
      return false;
    }
  }

  /// save data localy
  Future<bool> setValueMap(dynamic key, Map v) async {
    try {
      if (_prefs == null) return false;
      await _prefs?.setString(key.toString(), json.encode(v));
      return true;
    } catch (e, stack) {
      TalkerLoggerService.error("Error saving map $key", e, stack);
      return false;
    }
  }

  /// save data localy
  Future<bool> setValueString(dynamic key, String? v) async {
    try {
      if (_prefs == null) {
        await init();
        if (_prefs == null) return false;
      }
      if (v == null) {
        await _prefs?.remove(key.toString());
      } else {
        await _prefs?.setString(key.toString(), v);
      }
      return true;
    } catch (e) {
      TalkerLoggerService.error("Error saving string $key: $e");
      return false;
    }
  }

  /// save data localy
  Future<bool> setValueBool(dynamic key, bool v) async {
    try {
      if (_prefs == null) {
        await init();
        if (_prefs == null) return false;
      }
      await _prefs?.setBool(key.toString(), v);
      return true;
    } catch (e) {
      TalkerLoggerService.error("Error saving bool $key: $e");
      return false;
    }
  }

  /// save data localy
  Future<bool> setValueInt(dynamic key, int v) async {
    try {
      if (_prefs == null) {
        await init();
        if (_prefs == null) return false;
      }
      await _prefs?.setInt(key.toString(), v);
      return true;
    } catch (e) {
      TalkerLoggerService.error("Error saving int $key: $e");
      return false;
    }
  }

  /// get data localy
  String getValueString(dynamic key) {
    try {
      if (_prefs == null) return '';
      return _prefs?.getString(key.toString()) ?? '';
    } catch (e) {
      TalkerLoggerService.error("Error getting string $key: $e");
      return '';
    }
  }

  /// check if data exist
  bool checkValueExist(dynamic key) {
    if (_prefs == null) return false;
    return _prefs?.get(key.toString()) != null;
  }

  /// get data localy
  Map<String, dynamic> getValueMap(dynamic key) {
    try {
      if (_prefs == null) return {};
      return json.decode(_prefs?.getString(key.toString()) ?? '{}') ?? {};
    } catch (e, stack) {
      TalkerLoggerService.error("Error getting map $key", e, stack);
      return {};
    }
  }

  /// get data localy
  int getValueInt(dynamic key) {
    try {
      if (_prefs == null) return 0;
      return _prefs?.getInt(key.toString()) ?? 0;
    } catch (e, stack) {
      TalkerLoggerService.error("Error getting int $key", e, stack);
      return 0;
    }
  }

  /// get data localy
  bool getValueBool(dynamic key, {bool defaultValue = false}) {
    try {
      if (_prefs == null) return defaultValue;
      return _prefs?.getBool(key.toString()) ?? defaultValue;
    } catch (e, stack) {
      TalkerLoggerService.error("Error getting bool $key", e, stack);
      return defaultValue;
    }
  }
  Future<void> clearToken({bool? notify = true}) async {
    if (_prefs == null) await init();
    // Remove token from SharedPreferences
    await _prefs?.remove('token');
    // Also clear from memory to ensure it's not cached
    // Force a reload by ensuring _prefs is initialized
    if (notify == true) {
      notifyListeners();
    }
    debugPrint('Token cleared from storage');
  }

  Future<void> logout(BuildContext context,
      {bool viewAlert = false,
      bool skipServerLogout = false,
      bool skipNavigation = false}) async {
    if (viewAlert == true) {
      bool isLogout = await AlertsService.confirmMessage(
          context, AppStrings.logout.tr(),
          message: AppStrings.areYouSureYouWantToLogout.tr(),
          destructive: true,
          icon: Icon(Icons.logout_rounded,
              color: Color(AppColors.failureRed), size: 30));
      if (isLogout == false) return;
    }

    // Send the tracking points still in the queue while the token is valid, then forget them.
    if (!skipServerLogout) {
      try {
        await LocationTrackingService.instance.flush(force: true);
      } catch (_) {}
      // Still not uploaded (no connection): logging out deletes them, so ask first.
      final unsent = LocationTrackingService.instance.pendingTotal;
      if (unsent > 0 && context.mounted) {
        final go = await AlertsService.confirmMessage(
          context,
          AppStrings.trackingLogoutUnsentTitle.tr(),
          message: AppStrings.trackingLogoutUnsentMessage.tr(namedArgs: {'n': '$unsent'}),
          confirmText: AppStrings.logoutAnyway.tr(),
          destructive: true,
          icon: Icon(Icons.cloud_off_rounded, color: Color(AppColors.failureRed), size: 30),
        );
        if (!go) return;
      }
    }

    // Call logout API first while token is still present (backend expects the token)
    if (!skipServerLogout) {
      try {
        await DioHelper.postData(
          url: "/rm_users/v1/log_out",
          context: context,
          query: null,
          data: {},
        );
      } catch (e) {
        // Continue with local logout even if API fails (e.g., network, 401)
        debugPrint('Logout API call failed (continuing with local logout): $e');
      }
    }

    // Clear local data after API call
    await clearToken(notify: true);
    await setIsLogin(false, notify: true);

    // Clear refresh token and expiration dates
    if (_prefs != null) {
      await _prefs?.remove('refreshToken');
      await _prefs?.remove('accessTokenExpDate');
      await _prefs?.remove('refreshTokenExpDate');
    }

    // Clear cache data
    await CacheHelper.deleteData(key: "US1");
    await CacheHelper.deleteData(key: "US2");
    //  CacheHelper.deleteData(key: "USG");
    await CacheHelper.deleteData(key: "gDate");
    await CacheHelper.deleteData(key: "s1Date");
    await CacheHelper.deleteData(key: "s2Date");
    // لا تحذف fcm_token حتى start_app التالي (بعد اختيار الدومين) يبعته. احذف last_sent فقط.
    await CacheHelper.deleteData(key: "last_sent_fcm_token");
    await ProxyActionsService.clear();
    // Attendance reminders scheduled for this account must stop after logout.
    await CheckInScheduler.clear();
    await LocationTrackingService.instance.clearAll();

    // Clear static memory objects
    UserSettingConst.userSettings = null;
    UserSettingConst.userSettings2 = null;
    UserSettingConst.generalSettingsModel = null;

    // Do not clear domain selection on logout as requested by user
    // try {
    //   await DomainSelectionService.clearDomainSelectionOnLogout();
    //   if (context.mounted) DioHelper.initail(context);
    // } catch (e) {
    //   debugPrint('Error clearing domain selection: $e');
    // }

    debugPrint('User has been logged out, and token is cleared.');

    // Clear Dio headers after API call
    try {
      if (DioHelper.dio != null) {
        DioHelper.dio!.options.headers.remove('Authorization');
        DioHelper.dio!.options.headers.remove('device-unique-id');
      }
    } catch (e) {
      debugPrint('Error clearing Dio headers: $e');
    }

    notifyListeners();

    // Navigate to login screen after logout (unless skipNavigation is true)
    if (!skipNavigation && context.mounted) {
      try {
        context.goNamed(
          AppRoutes.login.name,
          pathParameters: {'lang': context.locale.languageCode},
        );
      } catch (e) {
        debugPrint('Error navigating to login after logout: $e');
      }
    }
  }
}
