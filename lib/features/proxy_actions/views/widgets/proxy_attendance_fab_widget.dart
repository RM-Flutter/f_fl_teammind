import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/services/app_theme_service.dart';
import '../../controllers/proxy_attendance_controller.dart';

/// The fingerprint button of the team screens: it always punches on behalf of an employee
/// (no "for me / on behalf" choice). Show it only when `ProxyActionsService.canAttendance`.
class ProxyAttendanceFabWidget extends StatelessWidget {
  final String heroTag;

  const ProxyAttendanceFabWidget({super.key, this.heroTag = 'team_fingerprint_proxy'});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: () => ProxyAttendanceController.start(context),
      backgroundColor: Color(AppColors.buttons),
      tooltip: 'proxy_attendance'.tr(),
      child: Icon(
        Icons.fingerprint_rounded,
        color: AppThemeService.colorPalette.fabIconColor.color,
      ),
    );
  }
}
