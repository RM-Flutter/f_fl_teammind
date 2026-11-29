import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/services/layout_service.dart';
import 'package:app_test/core/utils/custom_shimmer_loading/shimmer_animated_loading.dart';
import 'package:flutter/material.dart';
import 'package:app_test/core/constants/app_design.dart';

class HomeAppbarLoading extends StatelessWidget {
  const HomeAppbarLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(AppRadius.xl),
            bottomRight: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top,
          left: AppSizes.s16,
          right: AppSizes.s16),
      child: Column(
        children: [
          gapH18,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const ShimmerAnimatedLoading(
                width: AppSizes.s40,
                height: AppSizes.s40,
                circularRaduis: AppSizes.s40,
              ),
              gapW12,
              ShimmerAnimatedLoading(
                height: AppSizes.s32,
                width: LayoutService.getWidth(context) / 2,
              ),
              const Spacer(),
              const ShimmerAnimatedLoading(
                width: AppSizes.s40,
                height: AppSizes.s40,
                circularRaduis: AppSizes.s40,
              )
            ],
          ),
          gapH32,
          // As many placeholders as balance cards fit: 3 on phones, 4 / 6 on wider windows.
          Builder(builder: (context) {
            final columns = LayoutService.columns(context, compact: 3, medium: 4, expanded: 6);
            return Row(
              children: [
                for (var i = 0; i < columns; i++) ...[
                  if (i > 0) const SizedBox(width: AppSizes.s12),
                  const Expanded(
                    child: ShimmerAnimatedLoading(height: AppSizes.s120),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}
