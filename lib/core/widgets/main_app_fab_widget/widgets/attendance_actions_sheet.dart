import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/services/proxy_actions_service.dart';
import 'fab_choice_sheet.dart';

/// What the fingerprint floating button offers. A user allowed to punch on behalf of employees
/// (`proxy_actions.attendance`) first chooses: punch for myself (the button then opens the usual
/// punch methods) or punch on behalf of an employee. Everyone else gets the punch methods directly.
///
/// The on-behalf entry opens the `proxyActions` screen in its `attendance` mode, so this core
/// widget does not depend on the proxy_actions feature.
abstract class AttendanceActionsSheet {
  static Future<void> openOnBehalf(BuildContext context) async {
    await context.pushNamed(AppRoutes.proxyActions.name,
        pathParameters: {'lang': context.locale.languageCode},
        extra: {'mode': 'attendance', 'autoStart': 'attendance'});
  }

  /// Called before the fingerprint button opens its punch methods. True: open them (punch for
  /// myself). False: something else was done (on behalf, or the sheet was closed).
  static Future<bool> beforeOpen(BuildContext context, {required bool hasOwnMethods}) async {
    if (!ProxyActionsService.canAttendance) return true;
    if (!hasOwnMethods) {
      await openOnBehalf(context);
      return false;
    }
    final choice = await FabChoiceSheet.show(
      context,
      title: 'attendance_actions_title'.tr(),
      choices: [
        FabChoice(
          value: 'mine',
          icon: Icons.fingerprint_rounded,
          title: 'attendance_actions_mine'.tr(),
          subtitle: 'attendance_actions_mine_hint'.tr(),
        ),
        FabChoice(
          value: 'proxy',
          icon: Icons.supervisor_account_rounded,
          title: 'proxy_attendance'.tr(),
          subtitle: 'proxy_attendance_hint'.tr(),
        ),
      ],
    );
    if (choice == 'mine') return true;
    if (choice == 'proxy' && context.mounted) await openOnBehalf(context);
    return false;
  }
}
