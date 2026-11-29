import 'dart:async';

import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/services/alert_service/alerts_service.dart';
import 'package:app_test/core/widgets/app_bar_with_bookmark.widget.dart';
import 'package:app_test/core/widgets/app_card.widget.dart';
import 'package:app_test/core/widgets/app_section_header.widget.dart';
import 'package:app_test/core/widgets/custom_elevated_button.widget.dart';
import 'package:app_test/core/widgets/details_loading/details_loading.widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models/wuzzuf_job_model.dart';
import '../data/repos/wuzzuf_repo.dart';
import 'widgets/wuzzuf_common_widget.dart';

/// One job: header, facts, description / requirements / benefits, and the Apply button.
/// Pops with [WuzzufFailure.notFound] when the job was closed, so the list drops it.
class WuzzufJobDetailsScreen extends StatefulWidget {
  final int jobId;

  /// The job from the list, shown while the fresh copy loads.
  final WuzzufJobModel? initialJob;

  const WuzzufJobDetailsScreen({super.key, required this.jobId, this.initialJob});

  @override
  State<WuzzufJobDetailsScreen> createState() => _WuzzufJobDetailsScreenState();
}

class _WuzzufJobDetailsScreenState extends State<WuzzufJobDetailsScreen> {
  WuzzufJobModel? _job;
  WuzzufFailure? _failure;
  bool _loading = true;

  /// From the API (`has_applied`); also true right after this user's application was sent.
  bool get _applied => _job?.hasApplied ?? false;

  @override
  void initState() {
    super.initState();
    _job = widget.initialJob;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final result = await WuzzufRepo.getJob(context: context, jobId: widget.jobId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.isSuccess) {
        // Keep "applied" if it was already known (in case this response leaves the key out).
        _job = _applied && result.data != null && !result.data!.hasApplied ? result.data!.copyWithApplied() : result.data;
      } else {
        _failure = result.failure;
      }
    });
  }

  Future<void> _apply() async {
    final job = _job!;
    final sent = await context.pushNamed<bool>(
      AppRoutes.wuzzufApplyScreen.name,
      pathParameters: {'lang': context.locale.languageCode},
      extra: job,
    );
    if (!mounted) return;
    if (sent == true) setState(() => _job = job.copyWithApplied());
    // Sent, already applied (409) or closed: the server has the up-to-date state.
    if (sent != null) unawaited(_load());
    if (sent == true) {
      AlertsService.success(
        context: context,
        title: AppStrings.wuzzufApplySuccessTitle.tr(),
        message: AppStrings.wuzzufApplySuccess.tr(args: [job.companyName ?? job.title]),
      );
    }
  }

  void _close() => context.pop(_failure == WuzzufFailure.notFound ? WuzzufFailure.notFound : null);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _failure != WuzzufFailure.notFound,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: Color(AppColors.background),
        appBar: AppBarWithBookmark(
          backgroundColor: Color(AppColors.background),
          leading: const AppBackButton(),
          title: AppStrings.wuzzufJobDetails.tr(),
          routeName: AppRoutes.wuzzufJobDetailsScreen.name,
        ),
        body: _buildBody(),
        bottomNavigationBar: _job != null && _failure == null ? _buildApplyBar(_job!) : null,
      ),
    );
  }

  Widget _buildBody() {
    if (_failure == WuzzufFailure.unauthorized) return WuzzufMessageView.login(context);
    if (_failure != null) {
      final notFound = _failure == WuzzufFailure.notFound;
      return WuzzufMessageView(
        icon: notFound ? Icons.work_off_outlined : Icons.cloud_off_rounded,
        title: notFound ? AppStrings.wuzzufJobNotFound.tr() : AppStrings.somethingWentWrong.tr(),
        message: notFound ? null : WuzzufUi.failureMessage(_failure),
        actionTitle: notFound ? AppStrings.wuzzufBackToJobs.tr() : AppStrings.retry.tr(),
        onAction: notFound ? () async => _close() : _load,
      );
    }
    if (_job == null) return const DetailsLoadingWidget();

    final job = _job!;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.section),
        children: [
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          _buildHeader(job),
          const SizedBox(height: AppSpacing.section),
          _buildFacts(job),
          ..._section(AppStrings.wuzzufDescription.tr(), job.description),
          ..._section(AppStrings.wuzzufRequirements.tr(), job.requirements),
          ..._section(AppStrings.wuzzufBenefits.tr(), job.benefits),
        ],
      ),
    );
  }

  Widget _buildHeader(WuzzufJobModel job) {
    return AppCard(
      child: Column(
        children: [
          WuzzufCompanyBadge(name: job.companyName, size: 64),
          gapH12,
          Text(
            job.title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(AppColors.secondaryButton)),
          ),
          if (job.companyName != null) ...[
            gapH4,
            Text(job.companyName!, style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600)),
          ],
          gapH12,
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSizes.s6,
            runSpacing: AppSizes.s6,
            children: [
              if (job.jobType != null) WuzzufInfoChip(icon: Icons.schedule_rounded, label: job.jobType!),
              if (job.workPlace != null)
                WuzzufInfoChip(icon: WuzzufUi.workPlaceIcon(job.workPlace), label: WuzzufUi.workPlaceLabel(job.workPlace)),
              if (job.locationText(isArabic: context.locale.languageCode == 'ar') != null)
                WuzzufInfoChip(
                  icon: Icons.place_outlined,
                  label: job.locationText(isArabic: context.locale.languageCode == 'ar')!,
                ),
            ],
          ),
          if (job.publishedAt != null) ...[
            gapH10,
            Text(
              AppStrings.wuzzufPostedOn.tr(args: [WuzzufUi.formatDate(context, job.publishedAt!)]),
              style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFacts(WuzzufJobModel job) {
    final facts = <(IconData, String, String)>[
      if (job.jobLevel != null) (Icons.stairs_outlined, AppStrings.wuzzufJobLevel.tr(), job.jobLevel!),
      if (WuzzufUi.experienceLabel(job) != null)
        (Icons.trending_up_rounded, AppStrings.wuzzufExperience.tr(), WuzzufUi.experienceLabel(job)!),
      if (job.specialty != null) (Icons.category_outlined, AppStrings.wuzzufSpecialty.tr(), job.specialty!),
      if (job.educationLevel != null) (Icons.school_outlined, AppStrings.wuzzufEducationLevel.tr(), job.educationLevel!),
      if (job.nationality != null) (Icons.flag_outlined, AppStrings.nationality.tr(), job.nationality!),
      if (job.gender != null) (Icons.person_outline_rounded, AppStrings.gender.tr(), WuzzufUi.genderLabel(job.gender)),
      if (job.deadline != null)
        (Icons.event_available_outlined, AppStrings.deadline.tr(), WuzzufUi.formatDate(context, job.deadline!)),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 520 ? 3 : 2;
          final width = (constraints.maxWidth - (columns - 1) * AppSizes.s12) / columns;
          return Wrap(
            spacing: AppSizes.s12,
            runSpacing: AppSizes.s14,
            children: facts
                .map((f) => SizedBox(
                      width: width,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(f.$1, size: 18, color: Color(AppColors.buttons)),
                          gapW8,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f.$2, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                gapH2,
                                Text(f.$3, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          );
        },
      ),
    );
  }

  List<Widget> _section(String title, String? text) {
    if (text == null || text.trim().isEmpty) return const [];
    return [
      const SizedBox(height: AppSpacing.section),
      AppSectionHeader(title: title),
      const SizedBox(height: AppSpacing.sectionHeaderGap),
      AppCard(
        child: SizedBox(
          width: double.infinity,
          child: SelectableText(
            text.trim(),
            style: TextStyle(fontSize: 13.5, height: 1.6, color: Colors.grey.shade800),
          ),
        ),
      ),
    ];
  }

  Widget _buildApplyBar(WuzzufJobModel job) {
    final expired = job.isExpired;
    final String title;
    if (_applied) {
      title = AppStrings.wuzzufAlreadyApplied.tr();
    } else if (expired) {
      title = AppStrings.wuzzufApplicationsClosed.tr();
    } else {
      title = AppStrings.wuzzufApplyNow.tr();
    }
    final disabled = _applied || expired;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSizes.s8, AppSpacing.page, AppSizes.s12),
        child: CustomElevatedButton(
          title: title,
          icon: _applied ? Icons.check_circle_outline_rounded : (expired ? Icons.lock_clock_outlined : Icons.send_rounded),
          isFuture: false,
          backgroundColor: disabled ? Color(AppColors.disableButton) : null,
          onPressed: disabled ? () async {} : _apply,
        ),
      ),
    );
  }
}
