import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/utils/app_styles.dart';
import 'package:app_test/features/payrolls/shared/models/payroll_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Shows whether a payroll is approved, so a manager knows before opening it.
class PayrollStatusBadge extends StatelessWidget {
  final Status status;
  const PayrollStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status.key) {
      'paid' => (AppStrings.payrollStatusPaid.tr(), const Color(AppColors.green)),
      'publish' => (AppStrings.payrollStatusApproved.tr(), const Color(AppColors.green)),
      'pending' => (AppStrings.payrollStatusNotApproved.tr(), Colors.orange.shade800),
      'draft' => (AppStrings.payrollStatusDraft.tr(), Colors.grey.shade700),
      _ => (status.value ?? status.key ?? '', Colors.grey.shade700),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppRadius.button,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: AppStyles.content(context).copyWith(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
