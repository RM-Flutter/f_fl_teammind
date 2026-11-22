import 'package:flutter/material.dart';

import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/widgets/app_filter_actions.widget.dart';
import 'package:app_test/core/widgets/app_shortcut_card.widget.dart';

/// One card of a [FabChoiceSheet].
class FabChoice {
  final String value;
  final IconData icon;
  final String title;
  final String subtitle;

  const FabChoice({required this.value, required this.icon, required this.title, required this.subtitle});
}

/// The small bottom sheet a floating button opens when it has more than one action
/// (for myself / on behalf of an employee). Returns the picked [FabChoice.value], or null.
abstract class FabChoiceSheet {
  static Future<String?> show(BuildContext context,
      {required String title, required List<FabChoice> choices}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Color(AppColors.background),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSizes.s12, AppSpacing.page, AppSpacing.section),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 63,
                  height: AppSizes.s5,
                  decoration: BoxDecoration(
                    color: Color(AppColors.disableButton),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s20),
              AppFilterTitle(title),
              for (final c in choices) ...[
                const SizedBox(height: AppSpacing.cardGap),
                AppShortcutCard(
                  icon: c.icon,
                  title: c.title,
                  subtitle: c.subtitle,
                  onTap: () => Navigator.of(sheetContext).pop(c.value),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
