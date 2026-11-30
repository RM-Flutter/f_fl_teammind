import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/dio.dart';
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/shared.dart';
import 'package:app_test/core/services/domain_selection_service.dart';
import 'package:app_test/core/utils/app_styles.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Input-shaped button above the login button: always shows "Select company", with the current
/// domain and a globe at the side. A tap opens the company selection.
class LoginCompanyField extends StatefulWidget {
  const LoginCompanyField({super.key});

  @override
  State<LoginCompanyField> createState() => _LoginCompanyFieldState();
}

class _LoginCompanyFieldState extends State<LoginCompanyField> {
  bool _isOpening = false;

  Future<void> _selectCompany() async {
    if (_isOpening) return;
    _isOpening = true;
    FocusManager.instance.primaryFocus?.unfocus();
    await CacheHelper.deleteData(key: "last_sent_fcm_token");
    await DomainSelectionService.resetDomainSelection();
    if (!mounted) return;
    DioHelper.initail(context);
    context.goNamed(
      AppRoutes.splash.name,
      pathParameters: {'lang': context.locale.languageCode},
    );
  }

  @override
  Widget build(BuildContext context) {
    final hintStyle = AppStyles.hintTitleContent(context).copyWith(fontSize: 12);
    return TextFormField(
      readOnly: true,
      canRequestFocus: false,
      onTap: _selectCompany,
      decoration: InputDecoration(
        hintText: AppStrings.selectCompany.tr().toUpperCase(),
        hintStyle: hintStyle,
        hintMaxLines: 1,
        suffixIconConstraints: const BoxConstraints(minHeight: 36),
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(
              start: AppSizes.s8, end: AppSizes.s12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // A long domain is cut instead of covering "Select company".
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.s150),
                child: Text(
                  DomainSelectionService.currentCleanDomain,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: hintStyle,
                ),
              ),
              gapW8,
              const Icon(Icons.language, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
