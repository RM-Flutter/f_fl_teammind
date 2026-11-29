import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/services/app_config_service.dart';
import 'package:app_test/core/utils/custom_shimmer_loading/app_shimmer_list.dart';
import 'package:app_test/core/widgets/app_bar_with_bookmark.widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../controllers/wuzzuf_jobs_controller.dart';
import '../data/repos/wuzzuf_repo.dart';
import 'widgets/wuzzuf_common_widget.dart';
import 'widgets/wuzzuf_filter_sheet_widget.dart';
import 'widgets/wuzzuf_job_card_widget.dart';

/// Wuzzuf jobs board: every published job of every company on the master domain, with
/// search, filters and infinite scrolling. Needs a logged-in user.
class WuzzufJobsScreen extends StatefulWidget {
  const WuzzufJobsScreen({super.key});

  @override
  State<WuzzufJobsScreen> createState() => _WuzzufJobsScreenState();
}

class _WuzzufJobsScreenState extends State<WuzzufJobsScreen> {
  final WuzzufJobsController _controller = WuzzufJobsController();
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  late final bool _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = Provider.of<AppConfigService>(context, listen: false).token.isNotEmpty;
    _scroll.addListener(_onScroll);
    if (_isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _controller.init(context));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
      _controller.loadMore(context);
    }
  }

  Future<void> _openJob(int jobId) async {
    final result = await context.pushNamed<Object?>(
      AppRoutes.wuzzufJobDetailsScreen.name,
      pathParameters: {'lang': context.locale.languageCode},
      queryParameters: {'id': '$jobId'},
      extra: _controller.jobs.firstWhere((e) => e.id == jobId),
    );
    if (!mounted) return;
    if (result == WuzzufFailure.notFound) {
      _controller.removeJob(jobId);
      return;
    }
    // The user may have applied from the details: take the job again so the card shows it.
    final fresh = await WuzzufRepo.getJob(context: context, jobId: jobId);
    if (!mounted) return;
    if (fresh.isSuccess && fresh.data != null) {
      _controller.replaceJob(fresh.data!);
    } else if (fresh.failure == WuzzufFailure.notFound) {
      _controller.removeJob(jobId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        backgroundColor: Color(AppColors.background),
        appBar: AppBarWithBookmark(
          backgroundColor: Color(AppColors.background),
          leading: const AppBackButton(),
          title: AppStrings.wuzzufJobsTitle.tr(),
          routeName: AppRoutes.wuzzufJobsScreen.name,
        ),
        body: !_isLoggedIn
            ? WuzzufMessageView.login(context)
            : Column(
                children: [
                  _buildSearchRow(),
                  Expanded(child: _buildList()),
                ],
              ),
      ),
    );
  }

  Widget _buildSearchRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: (v) {
                setState(() {});
                _controller.onSearchChanged(context, v);
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: AppStrings.wuzzufSearchHint.tr(),
                fillColor: Color(AppColors.buttons).withValues(alpha: 0.05),
                isDense: true,
                contentPadding: const EdgeInsets.all(AppSizes.s8),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                          _controller.onSearchChanged(context, '');
                        },
                      ),
              ),
            ),
          ),
          gapW8,
          Consumer<WuzzufJobsController>(
            builder: (context, c, _) => Badge(
              isLabelVisible: c.filter.activeCount > 0,
              label: Text('${c.filter.activeCount}'),
              backgroundColor: Color(AppColors.buttons),
              child: IconButton.filledTonal(
                tooltip: AppStrings.filter.tr(),
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => WuzzufFilterSheet.show(
                  context,
                  controller: c,
                  onApply: (f) => c.applyFilter(context, f),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return Consumer<WuzzufJobsController>(
      builder: (context, c, _) {
        if (c.isLoading && c.jobs.isEmpty) return const AppShimmerList();

        if (c.failure == WuzzufFailure.unauthorized) return WuzzufMessageView.login(context);

        if (c.failure != null) {
          return WuzzufMessageView(
            icon: Icons.cloud_off_rounded,
            title: AppStrings.somethingWentWrong.tr(),
            message: WuzzufUi.failureMessage(c.failure),
            actionTitle: AppStrings.retry.tr(),
            onAction: () => c.refresh(context),
          );
        }

        if (c.jobs.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => c.refresh(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 420,
                  child: WuzzufMessageView(
                    icon: Icons.work_off_outlined,
                    title: AppStrings.wuzzufNoJobs.tr(),
                    message: c.filter.activeCount > 0 || c.searchText.isNotEmpty
                        ? AppStrings.wuzzufNoJobsHint.tr()
                        : null,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => c.refresh(context),
          child: ListView.separated(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.listBottom),
            itemCount: c.jobs.length + 2,
            separatorBuilder: (_, i) => i == 0 ? gapH4 : const SizedBox(height: AppSpacing.cardGap),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Text(
                  AppStrings.wuzzufJobsCount.tr(args: ['${c.total}']),
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                );
              }
              if (i == c.jobs.length + 1) {
                return c.isLoadingMore
                    ? const Padding(
                        padding: EdgeInsets.all(AppSizes.s12),
                        child: Center(child: CircularProgressIndicator.adaptive()),
                      )
                    : const SizedBox.shrink();
              }
              final job = c.jobs[i - 1];
              return WuzzufJobCard(
                job: job,
                applied: job.hasApplied,
                onTap: () => _openJob(job.id),
              );
            },
          ),
        );
      },
    );
  }
}
