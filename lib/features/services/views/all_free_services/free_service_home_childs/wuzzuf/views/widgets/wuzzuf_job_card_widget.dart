import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/widgets/app_card.widget.dart';
import 'package:app_test/core/widgets/app_status_badge.widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/models/wuzzuf_job_model.dart';
import 'wuzzuf_common_widget.dart';

/// One job in the jobs list: company badge, title, company, chips and the deadline.
class WuzzufJobCard extends StatelessWidget {
  final WuzzufJobModel job;
  final bool applied;
  final VoidCallback onTap;

  const WuzzufJobCard({super.key, required this.job, required this.applied, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final experience = WuzzufUi.experienceLabel(job);
    return AppCard(
      animateIn: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WuzzufCompanyBadge(name: job.companyName),
              gapW12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(AppColors.secondaryButton),
                      ),
                    ),
                    if (job.companyName != null) ...[
                      gapH2,
                      Text(
                        job.companyName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ],
                ),
              ),
              if (applied) ...[
                gapW8,
                AppStatusBadge(
                  label: AppStrings.wuzzufAppliedBadge.tr(),
                  color: Color(AppColors.successGreen),
                  icon: Icons.check_rounded,
                ),
              ],
            ],
          ),
          gapH12,
          Wrap(
            spacing: AppSizes.s6,
            runSpacing: AppSizes.s6,
            children: [
              if (job.jobType != null) WuzzufInfoChip(icon: Icons.schedule_rounded, label: job.jobType!),
              if (job.workPlace != null)
                WuzzufInfoChip(
                  icon: WuzzufUi.workPlaceIcon(job.workPlace),
                  label: WuzzufUi.workPlaceLabel(job.workPlace),
                ),
              if (job.locationText(isArabic: context.locale.languageCode == 'ar') != null)
                WuzzufInfoChip(
                  icon: Icons.place_outlined,
                  label: job.locationText(isArabic: context.locale.languageCode == 'ar')!,
                ),
              if (experience != null) WuzzufInfoChip(icon: Icons.trending_up_rounded, label: experience),
              if (job.jobLevel != null) WuzzufInfoChip(icon: Icons.stairs_outlined, label: job.jobLevel!),
            ],
          ),
          if (job.deadline != null) ...[
            gapH10,
            Row(
              children: [
                Icon(Icons.event_available_outlined, size: 14, color: Colors.grey.shade500),
                gapW4,
                Text(
                  AppStrings.wuzzufApplyBefore.tr(args: [WuzzufUi.formatDate(context, job.deadline!)]),
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
