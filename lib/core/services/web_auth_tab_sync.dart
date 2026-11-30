// Web only: keeps the login state the same in every open browser tab.
// All tabs share one localStorage, but each tab keeps its own in-memory copy of
// SharedPreferences. When another tab logs in or out, this tab reloads so it
// picks up the new state instead of sending an old token. No-op on mobile.
export 'web_auth_tab_sync_stub.dart'
    if (dart.library.html) 'web_auth_tab_sync_web_impl.dart';
