import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/widgets/custom_elevated_button.widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/wuzzuf_job_model.dart';
import '../../data/repos/wuzzuf_repo.dart';

/// Shared bits of the Wuzzuf screens: labels, chips and full-page states.
abstract class WuzzufUi {
  static String workPlaceLabel(String? value) {
    switch (value) {
      case 'onSite':
        return AppStrings.wuzzufOnSite.tr();
      case 'remote':
        return AppStrings.wuzzufRemote.tr();
      case 'hybrid':
        return AppStrings.wuzzufHybrid.tr();
      default:
        return value ?? '';
    }
  }

  static IconData workPlaceIcon(String? value) {
    switch (value) {
      case 'remote':
        return Icons.home_work_outlined;
      case 'hybrid':
        return Icons.sync_alt_rounded;
      default:
        return Icons.apartment_rounded;
    }
  }

  static String genderLabel(String? value) {
    switch (value?.toLowerCase()) {
      case 'male':
        return AppStrings.wuzzufMale.tr();
      case 'female':
        return AppStrings.wuzzufFemale.tr();
      case 'any':
      case 'both':
        return AppStrings.wuzzufAnyGender.tr();
      default:
        return value ?? '';
    }
  }

  static String? experienceLabel(WuzzufJobModel job) {
    final from = job.experienceFrom;
    final to = job.experienceTo;
    if (from == null && to == null) return null;
    if (from != null && to != null) {
      return AppStrings.wuzzufExperienceRange.tr(args: ['$from', '$to']);
    }
    return AppStrings.wuzzufExperienceFrom.tr(args: ['${from ?? to}']);
  }

  static String formatDate(BuildContext context, DateTime date) =>
      DateFormat('d MMM yyyy', context.locale.languageCode).format(date);

  static String failureMessage(WuzzufFailure? failure) {
    switch (failure) {
      case WuzzufFailure.alreadyApplied:
        return AppStrings.wuzzufAlreadyAppliedMsg.tr();
      case WuzzufFailure.notFound:
        return AppStrings.wuzzufJobNotFound.tr();
      case WuzzufFailure.deadlinePassed:
        return AppStrings.wuzzufDeadlinePassed.tr();
      case WuzzufFailure.unauthorized:
        return AppStrings.wuzzufLoginRequired.tr();
      case WuzzufFailure.network:
        return AppStrings.wuzzufNetworkError.tr();
      default:
        return AppStrings.wuzzufGenericError.tr();
    }
  }
}

/// A small grey pill with an icon (job type, work place, location...).
class WuzzufInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const WuzzufInfoChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = Color(AppColors.buttons);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          gapW4,
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: Colors.grey.shade800),
            ),
          ),
        ],
      ),
    );
  }
}

/// Square company badge with the first letter of the company name.
class WuzzufCompanyBadge extends StatelessWidget {
  final String? name;
  final double size;

  const WuzzufCompanyBadge({super.key, this.name, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final color = Color(AppColors.buttons);
    final letter = (name ?? '').trim().isEmpty ? '' : name!.trim().characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: letter.isEmpty
          ? Icon(Icons.business_rounded, color: color, size: size * 0.5)
          : Text(letter, style: TextStyle(color: color, fontSize: size * 0.42, fontWeight: FontWeight.w700)),
    );
  }
}

/// Full-page message with an icon and an optional action (error, login needed, empty).
class WuzzufMessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionTitle;
  final Future<void> Function()? onAction;

  const WuzzufMessageView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionTitle,
    this.onAction,
  });

  /// "Log in to see and apply for jobs" + Login button.
  factory WuzzufMessageView.login(BuildContext context) => WuzzufMessageView(
        icon: Icons.lock_outline_rounded,
        title: AppStrings.wuzzufLoginRequiredTitle.tr(),
        message: AppStrings.wuzzufLoginRequired.tr(),
        actionTitle: AppStrings.login.tr(),
        onAction: () async => context.goNamed(
          AppRoutes.login.name,
          pathParameters: {'lang': context.locale.languageCode},
        ),
      );

  @override
  Widget build(BuildContext context) {
    final color = Color(AppColors.buttons);
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.pageAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.08), shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: color),
            ),
            gapH16,
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (message != null) ...[
              gapH8,
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.5),
              ),
            ],
            if (actionTitle != null && onAction != null) ...[
              gapH20,
              CustomElevatedButton(
                title: actionTitle!,
                onPressed: onAction!,
                width: 200,
                isFuture: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
