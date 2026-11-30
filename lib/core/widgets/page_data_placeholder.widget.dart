import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/utils/app_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Shown instead of a control panel page (FAQ, company policy, ...).
///
/// Without [errorMessage] the page has no data yet, so it asks to add it from the
/// control panel. With [errorMessage] the request failed, so it offers a retry.
class PageDataPlaceholder extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback onRetry;

  const PageDataPlaceholder({super.key, this.errorMessage, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final hasError = errorMessage != null;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasError ? Icons.error_outline : Icons.post_add_outlined,
              size: AppSizes.s64,
              color: Color(AppColors.secondaryButton),
            ),
            gapH16,
            Text(
              hasError ? errorMessage! : AppStrings.noPageData.tr(),
              textAlign: TextAlign.center,
              style: AppStyles.heading(context).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (!hasError) ...[
              gapH8,
              Text(
                AppStrings.addPageDataFromControlPanel.tr(),
                textAlign: TextAlign.center,
                style: AppStyles.greyContent(context).copyWith(fontSize: 14),
              ),
            ],
            if (hasError) ...[
              gapH16,
              ElevatedButton(onPressed: onRetry, child: Text(AppStrings.retry.tr())),
            ],
          ],
        ),
      ),
    );
  }
}
