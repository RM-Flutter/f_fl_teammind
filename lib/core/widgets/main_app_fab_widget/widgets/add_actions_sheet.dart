import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/services/proxy_actions_service.dart';
import 'fab_choice_sheet.dart';

/// What the "+" floating button offers. A user allowed to create leaves on behalf of employees
/// (`proxy_actions.leave_create`) gets a small sheet: a request for themselves, or a leave on
/// behalf of an employee. Everyone else goes straight to "add request", as before.
/// Attendance on behalf lives on the fingerprint button ([AttendanceActionsSheet]).
///
/// The on-behalf entry opens the `proxyActions` screen in its `leave` mode with
/// `extra: {'mode': 'leave', 'autoStart': 'leave'}`, so this core widget does not depend on the
/// proxy_actions feature.
abstract class AddActionsSheet {
  static bool get hasChoices => ProxyActionsService.canCreateLeave;

  static Future<Object?> openAddRequest(BuildContext context) {
    return context.pushNamed(AppRoutes.addRequest.name,
        pathParameters: {'type': 'mine', 'lang': context.locale.languageCode});
  }

  /// Requests on behalf of employees: the leave form starts at once, and the screen lists the
  /// leaves already created on someone's behalf.
  static Future<void> openOnBehalf(BuildContext context, {bool autoStart = true}) async {
    await context.pushNamed(AppRoutes.proxyActions.name,
        pathParameters: {'lang': context.locale.languageCode},
        extra: {'mode': 'leave', if (autoStart) 'autoStart': 'leave'});
  }

  /// The "+" action: the sheet when there is a choice, otherwise "add request" directly.
  /// Returns what the "add request" screen returned (true when a request was sent), else null.
  static Future<Object?> onPlusPressed(BuildContext context) async {
    if (!hasChoices) return openAddRequest(context);
    final choice = await FabChoiceSheet.show(
      context,
      title: 'add_actions_title'.tr(),
      choices: [
        FabChoice(
          value: 'mine',
          icon: Icons.add_circle_outline_rounded,
          title: 'add_actions_my_request'.tr(),
          subtitle: 'add_actions_my_request_hint'.tr(),
        ),
        FabChoice(
          value: 'leave',
          icon: Icons.event_available_rounded,
          title: 'proxy_new_request'.tr(),
          subtitle: 'proxy_new_request_hint'.tr(),
        ),
      ],
    );
    if (choice == null || !context.mounted) return null;
    if (choice == 'mine') return openAddRequest(context);
    await openOnBehalf(context);
    return null;
  }
}
