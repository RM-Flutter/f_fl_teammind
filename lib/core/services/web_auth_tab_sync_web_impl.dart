import 'dart:async';
import 'dart:html' as html;

import 'package:flutter/foundation.dart';

/// Web: reloads this tab when another tab logs in, logs out or switches account.
abstract class WebAuthTabSync {
  // SharedPreferences on web saves each key in localStorage with the "flutter." prefix.
  static const String _tokenKey = 'flutter.token';

  static bool _listening = false;
  static Timer? _debounce;

  /// Call once in main(), after CacheHelper.init().
  static void init() {
    if (_listening) return;
    _listening = true;
    // The storage event fires only in the other tabs, never in the tab that made the change.
    html.window.onStorage.listen((event) {
      // key == null means localStorage.clear() in another tab.
      if (event.key != null && event.key != _tokenKey) return;
      if (_sameToken(event.oldValue, event.newValue)) return;
      // Login saves several keys one after another; wait for them before reloading.
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), () {
        debugPrint('Login state changed in another tab, reloading this tab');
        html.window.location.reload();
      });
    });
  }

  static bool _sameToken(String? oldValue, String? newValue) =>
      _clean(oldValue) == _clean(newValue);

  static String _clean(String? value) {
    final v = (value ?? '').replaceAll('"', '').trim();
    return v == 'null' ? '' : v;
  }
}
