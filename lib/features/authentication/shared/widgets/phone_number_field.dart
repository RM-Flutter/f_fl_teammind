import 'package:easy_localization/easy_localization.dart' as locale;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart' as intl_phone_field;
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/shared.dart';

import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/services/localization_service.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/platform/platform_is.dart';
import '../../../../core/utils/app_styles.dart';

class PhoneNumberField extends StatefulWidget {
  final TextEditingController controller;
  final TextEditingController countryCodeController;
  final String? initialCountry;
  final String? phoneError;
  final void Function()? triggerFunction;

  /// When set, the field starts on this country (ISO2, e.g. `EG`) and dial code
  /// (e.g. `+20`) instead of the one detected from the IP. Used to restore a
  /// saved login.
  final String? forcedCountryIso;
  final String? forcedDialCode;

  /// Accepts one more digit when the number starts with 0 (e.g. `01012345678`).
  /// Only for endpoints where the backend drops this 0, like the login.
  final bool allowLeadingZero;

  const PhoneNumberField({
    super.key,
    required this.controller,
    this.triggerFunction,
    this.phoneError,
    this.initialCountry ,
    this.forcedCountryIso,
    this.forcedDialCode,
    this.allowLeadingZero = false,
    required this.countryCodeController,
  });

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  /// The package countries with room for the leading 0.
  static final List<Country> _leadingZeroCountries = countries
      .map((c) => Country(
            name: c.name,
            flag: c.flag,
            code: c.code,
            dialCode: c.dialCode,
            nameTranslations: c.nameTranslations,
            regionCode: c.regionCode,
            minLength: c.minLength,
            maxLength: c.maxLength + 1,
          ))
      .toList();

  int maxLength = 14;
  int minLength = 7;
  String? detectedCountryCode = CacheHelper.getString("flag");
  bool _isFiltering = false; // لمنع loop في listener

  String get _initialCountryCode =>
      widget.forcedCountryIso ?? detectedCountryCode ?? widget.initialCountry ?? "EG";

  // The extra digit is only for numbers that start with 0.
  TextEditingValue _limitLength(TextEditingValue oldValue, TextEditingValue newValue) =>
      LengthLimitingTextInputFormatter(
        newValue.text.startsWith('0') ? maxLength : maxLength - 1,
      ).formatEditUpdate(oldValue, newValue);

  @override
  void initState() {
    super.initState();
    widget.countryCodeController.text =
        widget.forcedDialCode ?? CacheHelper.getString("flagCode");

    if (widget.allowLeadingZero) {
      final country = _leadingZeroCountries.firstWhere(
        (c) => c.code == _initialCountryCode,
        orElse: () => _leadingZeroCountries.first,
      );
      minLength = country.minLength;
      maxLength = country.maxLength;
    }

    // على الويب، إضافة listener لمنع إدخال الحروف
    if (kIsWeb || PlatformIs.web) {
      widget.controller.addListener(_filterNonNumericOnWeb);
    }
  }

  @override
  void dispose() {
    // إزالة listener عند التخلص من الـ widget
    if (kIsWeb || PlatformIs.web) {
      widget.controller.removeListener(_filterNonNumericOnWeb);
    }
    super.dispose();
  }

  // دالة لتصفية الحروف على الويب
  void _filterNonNumericOnWeb() {
    if ((kIsWeb || PlatformIs.web) && !_isFiltering) {
      final text = widget.controller.text;
      final filteredText = text.replaceAll(RegExp(r'[^0-9]'), '');
      if (text != filteredText) {
        _isFiltering = true;
        // إذا كان هناك حروف، تحديث النص بدون الحروف
        final selectionOffset = widget.controller.selection.baseOffset;
        widget.controller.value = TextEditingValue(
          text: filteredText,
          selection: TextSelection.collapsed(
            offset: selectionOffset > filteredText.length
                ? filteredText.length
                : selectionOffset,
          ),
        );
        _isFiltering = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print("detectedCountryCode is --> ${CacheHelper.getString("flag")}");
    print("detectedCountryCode is --> ${CacheHelper.getString("flagCode")}");
    return Directionality(
      textDirection: LocalizationService.isArabic(context: context)
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: intl_phone_field.IntlPhoneField(
        controller: widget.controller,
        invalidNumberMessage: AppStrings.pleaseEnterValidPhoneNumber.tr(),
        languageCode: context.locale.languageCode,
        decoration: InputDecoration(
          errorText: widget.phoneError,
          hintText: AppStrings.yourPhone.tr().toUpperCase(),
          hintStyle: AppStyles.hintTitleContent(context).copyWith(fontSize: 12),
          counter: const SizedBox.shrink(),
        ),
        initialCountryCode: _initialCountryCode,
        countries: widget.allowLeadingZero ? _leadingZeroCountries : null,
        inputFormatters: widget.allowLeadingZero
            ? [TextInputFormatter.withFunction(_limitLength)]
            : null,
        onChanged: (value) {
          // على الويب، التأكد من أن الرقم يحتوي على أرقام فقط
          if ((kIsWeb || PlatformIs.web) && !_isFiltering) {
            final phoneNumber = value.number.replaceAll(RegExp(r'[^0-9]'), '');
            if (phoneNumber != value.number) {
              _isFiltering = true;
              // إذا كان هناك حروف، تحديث الـ controller
              final currentText = widget.controller.text;
              final filteredText = currentText.replaceAll(RegExp(r'[^0-9]'), '');
              if (currentText != filteredText) {
                widget.controller.value = TextEditingValue(
                  text: filteredText,
                  selection: TextSelection.collapsed(offset: filteredText.length),
                );
              }
              _isFiltering = false;
            }
          }

          if (value.number.length >= minLength && value.number.length <= maxLength) {
            widget.triggerFunction?.call();
          }
        },
        validator: (val) {
          if (val == null || val.number.isEmpty) {
            return AppStrings.pleaseEnterValidPhoneNumber.tr();
          }
          // التحقق من أن الرقم يحتوي على أرقام فقط
          final phoneNumber = val.number.trim();
          if (!RegExp(r'^[0-9]+$').hasMatch(phoneNumber)) {
            return AppStrings.pleaseEnterValidPhoneNumber.tr();
          }
          if (phoneNumber.length < minLength || phoneNumber.length > maxLength) {
            return AppStrings.pleaseEnterValidPhoneNumber.tr();
          }
          return null;
        },
        onCountryChanged: (country) {
          setState(() {
            minLength = country.minLength;
            maxLength = country.maxLength;
          });
          widget.countryCodeController.text = '+${country.dialCode}';
        },
        disableAutoFillHints: false,
        disableLengthCheck: false,
        keyboardType: TextInputType.phone,
        flagsButtonMargin: const EdgeInsets.symmetric(
          horizontal: AppSizes.s12,
        ),
        dropdownIcon: const Icon(
          Icons.arrow_drop_down,
        ),
        dropdownTextStyle:
        AppStyles.bodyTextContent(context).copyWith(fontWeight: FontWeight.bold),
        dropdownIconPosition: intl_phone_field.IconPosition.trailing,
        showCursor: true,
        dropdownDecoration: BoxDecoration(
          border: LocalizationService.isArabic(context: context)
              ? Border(
              left: BorderSide(color: Color(AppColors.divider), width: 1.4))
              : Border(
            right: BorderSide(color: Color(AppColors.divider), width: 1.4),
          ),
        ),
        pickerDialogStyle: PickerDialogStyle(
          backgroundColor: Color(AppColors.background),
          padding: const EdgeInsets.symmetric(
              vertical: AppSizes.s16, horizontal: AppSizes.s6,),
        ),
        textAlign: TextAlign.start,
      ),
    );
  }
}
