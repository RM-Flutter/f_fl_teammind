import 'package:app_test/core/services/app_error_reporter.dart';
import 'dart:convert';
import 'package:app_test/core/constants/app_constants.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/constants/user_consts.dart';
import 'package:app_test/core/models/settings/user_settings.model.dart';
import 'package:app_test/core/services/alert_service/alerts_service.dart';
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/dio.dart';
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/shared.dart';
import 'package:app_test/features/payrolls/shared/models/payroll_model.dart';
import 'package:app_test/features/payrolls/shared/repos/payroll_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:html' if (dart.library.io) '../../../../../core/services/dart_html_stub.dart' as html;


class PayrollDetailsViewModel extends ChangeNotifier {
  PayrollModel? payroll;
  UserSettingsModel? currentUserSettings;
  bool isLoading = true;
  bool isLoadingPdf = true;
  String? localFilePath;
  void updateLoadingStatus({required bool laodingValue}) {
    isLoading = laodingValue;
    notifyListeners();
  }

  Future<void> initializePayrollDetailsScreen(
      {required BuildContext context,
        required String? payrollId,
        String? empId}) async {
    if (payrollId == null) return;
    updateLoadingStatus(laodingValue: true);
    var jsonString;
    UserSettingsModel userSettingsModel;
    var gCache;
    jsonString = CacheHelper.getString("US1");
    if (jsonString != null && jsonString.isNotEmpty && jsonString != "") {
      gCache = json.decode(jsonString) as Map<String, dynamic>; // Convert String back to JSON
      UserSettingConst.userSettings = UserSettingsModel.fromJson(gCache);
    }
    userSettingsModel = UserSettingsModel.fromJson(gCache);
    currentUserSettings = userSettingsModel;
    await _getPayrollDetailsData(
        context: context, payrollId: payrollId, empId: empId);
    updateLoadingStatus(laodingValue: false);
  }
  downloadPdf(context, id , {slug}) async {
    isLoadingPdf = true;
    notifyListeners();
    try {
      final pdfUrl = '${AppConstants.baseUrl}/rm_payroll/v1/payroll/$id/pdf';

      if (kIsWeb) {
        // الويب: نفتح التاب الجديدة فوراً (قبل أي await) عشان المتصفح ميمنعهاش كـ popup،
        // وبعدين نجيب الملف بالتوكن عن طريق Dio. الـ fetch القديم كان من غير Authorization
        // فالسيرفر بيرجع JSON 401 بيتحفظ كـ .pdf ويظهر "Failed to load PDF document".
        final dynamic pdfTab = html.window.open('', '_blank');
        try {
          final response = await DioHelper.getDataAsBytes(context: context, url: pdfUrl);
          final bytes = _responseBytes(response.data);
          if (!_isPdf(bytes)) {
            try {
              pdfTab?.close();
            } catch (_) {}
            isLoadingPdf = false;
            AlertsService.error(
                context: context,
                message: _serverMessage(bytes) ?? AppStrings.somethingWentWrong.tr(),
                title: AppStrings.failed.tr());
            notifyListeners();
            return;
          }
          final blob = html.Blob([bytes], 'application/pdf');
          final blobUrl = html.Url.createObjectUrlFromBlob(blob);

          // فتح في تاب جديدة
          if (pdfTab != null) {
            pdfTab.location.href = blobUrl;
          } else {
            html.window.open(blobUrl, '_blank');
          }

          // وتنزيل الملف كمان
          final anchor = html.AnchorElement(href: blobUrl)
            ..download = 'payroll_$id.pdf'
            ..style.display = 'none';
          html.document.body?.append(anchor);
          anchor.click();
          anchor.remove();
          // التاب الجديدة محتاجة الرابط لحد ما تحمّل، فنلغيه بعد شوية
          Future.delayed(const Duration(minutes: 1), () => html.Url.revokeObjectUrl(blobUrl));

          isLoadingPdf = false;
          AlertsService.success(
              context: context,
              message: AppStrings.saveSucessFull.tr(),
              title: AppStrings.saved.tr());
          notifyListeners();
        } catch (e) {
          debugPrint('Error loading payroll PDF on web: $e');
          try {
            pdfTab?.close();
          } catch (_) {}
          isLoadingPdf = false;
          AlertsService.error(
              context: context,
              message: AppErrorReporter.safeMessage(e),
              title: AppStrings.failed.tr());
          notifyListeners();
        }
      } else {
        // For mobile, use path_provider
        var dir = await getApplicationDocumentsDirectory();
        String filePath = '${dir.path}/payroll_$id.pdf';
        await DioHelper.downloadData(context: context,
          url: pdfUrl,
          savePath: filePath,
        );
        localFilePath = filePath;
        isLoadingPdf = false;
        AlertsService.success(
            context: context,
            message: AppStrings.saveSucessFull.tr(),
            title: AppStrings.saved.tr());
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error downloading PDF: $e");
      isLoadingPdf = false;
      AlertsService.error(
          context: context,
          message: AppErrorReporter.safeMessage(e),
          title: AppStrings.failed.tr());
      notifyListeners();
    }
  }
  static Uint8List _responseBytes(dynamic data) {
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    return Uint8List(0);
  }

  /// كل ملف PDF بيبدأ بـ "%PDF"
  static bool _isPdf(Uint8List bytes) =>
      bytes.length > 4 &&
      bytes[0] == 0x25 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x44 &&
      bytes[3] == 0x46;

  /// لو السيرفر رجع JSON بدل الملف، نطلع الرسالة اللي فيه
  static String? _serverMessage(Uint8List bytes) {
    try {
      final decoded = json.decode(utf8.decode(bytes));
      if (decoded is Map && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {}
    return null;
  }

  Future<void> _getPayrollDetailsData(
      {required BuildContext context,
        required String payrollId,
        String? empId}) async {
    try {
      final result = await PayrollRepo.getSinglePayrollById(
          context: context,
          payrollId: payrollId,
          empId: empId,
          withValues: ['user_id']);
      if (result.success && result.data != null) {
        payroll = PayrollModel.fromJson(result.data?['item']);
      }
    } catch (err, t) {
      debugPrint(
          "error while getting Payroll Details  ${err.toString()} at :- $t");
    }
  }
}
