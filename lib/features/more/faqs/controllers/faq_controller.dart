import 'package:easy_localization/easy_localization.dart';
import 'package:app_test/core/services/app_error_reporter.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:app_test/features/more/faqs/data/remote_data/faqs_repo.dart';
import 'package:app_test/features/more/faqs/data/models/get_faq_model.dart';

class FaqModelProvider extends ChangeNotifier{
  bool isLoading = false;
  String? errorMessage;
  FaqModel? faqModel;

  List<Questions> get questions => faqModel?.page?.questions ?? [];

  Future<void> getFaq(BuildContext context) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final response = await FaqsRepo.getFaq(context);
      // A page that was not added yet comes as 404, or as 200 without "page".
      if (response.statusCode == 200 || response.statusCode == 404) {
        faqModel = response.data is Map<String, dynamic> ? FaqModel.fromJson(response.data) : null;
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
