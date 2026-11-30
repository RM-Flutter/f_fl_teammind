import 'package:easy_localization/easy_localization.dart';
import 'package:app_test/core/services/app_error_reporter.dart';
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/dio.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

class GeneralController extends ChangeNotifier{
  bool isLoading = false;
  String? errorMessage;

  String? dataTitle;
  String? dataContent;
  String? dataimage;

  bool get hasData => (dataContent?.trim().isNotEmpty ?? false) || dataimage != null;

  Future<void> getGeneralData(BuildContext context) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final response = await DioHelper.getData(
        url: "/rm_page/v1/show",
        query: {
          "slug": "company-policy"
        },
        sendLang: true,
        context : context,
      );
      // A page that was not added yet comes as 404, or as 200 without "page".
      if (response.statusCode == 200 || response.statusCode == 404) {
        final page = response.data is Map ? response.data['page'] : null;
        if (page is Map) {
          dataTitle = page['title']?.toString();
          dataContent = page['content']?.toString();
          final cover = page['cover_mobile'];
          if (cover is List && cover.isNotEmpty) {
            dataimage = cover[0]['file']?.toString();
          }
        }
      } else {
        errorMessage = 'something_went_wrong'.tr();
      }
    } on DioException catch (_) {
      errorMessage = 'something_went_wrong'.tr();
    } catch (error, stackTrace) {
      errorMessage = AppErrorReporter.safeMessage(error, stackTrace: stackTrace);
    }
    isLoading = false;
    // The screen may be closed before the response comes.
    if (context.mounted) notifyListeners();
  }
}
