import 'package:app_test/core/services/app_error_reporter.dart';
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/dio.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/wuzzuf_job_model.dart';

/// Why a Wuzzuf call failed, so the UI can show the right message.
enum WuzzufFailure {
  /// 409: this user already applied to this job.
  alreadyApplied,

  /// 404: the job does not exist or was closed.
  notFound,

  /// 422: the deadline has passed.
  deadlinePassed,

  /// 401, or the server's generic 500 that it also returns for a missing token.
  unauthorized,

  /// No internet / timeout.
  network,

  /// Anything else (the server returns a generic 500 for invalid fields).
  unknown,
}

class WuzzufResult<T> {
  final T? data;
  final WuzzufFailure? failure;
  final String? message;

  const WuzzufResult.success(this.data)
      : failure = null,
        message = null;

  const WuzzufResult.failure(this.failure, [this.message]) : data = null;

  bool get isSuccess => failure == null;
}

/// The Wuzzuf jobs board (backend package on the master domain: companies publish jobs
/// from their dashboard, the master lists them, and applications are forwarded to the
/// company that owns the job). All endpoints need a logged-in user.
///
/// It uses [DioHelper] (not `DioApiService`) because the screens need the HTTP status
/// (409 / 404 / 422), and [DioHelper] returns every status below 500 as a response.
abstract class WuzzufRepo {
  static const String _base = '/v1/wuzzuf';

  static Future<WuzzufResult<WuzzufLookupsModel>> getLookups({required BuildContext context}) {
    return _run(() async {
      final response = await DioHelper.getData(url: '$_base/lookups', query: null, context: context);
      return _parse(response, (body) {
        final data = body['data'];
        return WuzzufLookupsModel.fromJson(data is Map ? Map<String, dynamic>.from(data) : {});
      });
    });
  }

  /// [filters] keys: `q`, `job_type_id`, `job_level_id`, `specialty_id`,
  /// `education_level_id`, `work_place`, `country_id`, `state_id`. Null / empty values are dropped.
  static Future<WuzzufResult<WuzzufJobsPageModel>> getJobs({
    required BuildContext context,
    required int page,
    Map<String, dynamic> filters = const {},
  }) {
    final query = <String, dynamic>{'page': page};
    filters.forEach((key, value) {
      if (value != null && value.toString().trim().isNotEmpty) query[key] = value;
    });
    return _run(() async {
      final response = await DioHelper.getData(url: '$_base/jobs', query: query, context: context);
      return _parse(response, (body) => WuzzufJobsPageModel.fromJson(Map<String, dynamic>.from(body)));
    });
  }

  static Future<WuzzufResult<WuzzufJobModel>> getJob({
    required BuildContext context,
    required int jobId,
  }) {
    return _run(() async {
      final response = await DioHelper.getData(url: '$_base/jobs/$jobId', query: null, context: context);
      return _parse(response, (body) {
        final data = body['data'];
        return WuzzufJobModel.fromJson(data is Map ? Map<String, dynamic>.from(data) : {});
      });
    });
  }

  /// Sends the application as multipart/form-data. [fields] holds the text fields
  /// (empty values are dropped); [cvBytes] is the CV file (pdf / doc / docx, max 5MB).
  /// Returns the new application id.
  static Future<WuzzufResult<int?>> apply({
    required BuildContext context,
    required int jobId,
    required Map<String, dynamic> fields,
    required List<int> cvBytes,
    required String cvFileName,
  }) {
    final map = <String, dynamic>{};
    fields.forEach((key, value) {
      if (value != null && value.toString().trim().isNotEmpty) map[key] = value.toString().trim();
    });
    map['cv'] = MultipartFile.fromBytes(cvBytes, filename: cvFileName);
    final formData = FormData.fromMap(map);

    return _run(() async {
      final response = await DioHelper.postData(
        url: '$_base/jobs/$jobId/apply',
        query: null,
        data: formData,
        context: context,
      );
      return _parse(response, (body) {
        final data = body['data'];
        return data is Map ? int.tryParse('${data['id']}') : null;
      });
    });
  }

  static WuzzufResult<T> _parse<T>(Response response, T Function(Map body) builder) {
    final body = response.data;
    final status = response.statusCode ?? 0;
    final message = body is Map ? body['message']?.toString() : null;
    if (status >= 200 && status < 300 && body is Map && body['status'] == true) {
      return WuzzufResult.success(builder(body));
    }
    return WuzzufResult.failure(_failureFor(status), message);
  }

  static WuzzufFailure _failureFor(int status) {
    switch (status) {
      case 409:
        return WuzzufFailure.alreadyApplied;
      case 404:
        return WuzzufFailure.notFound;
      case 422:
        return WuzzufFailure.deadlinePassed;
      case 401:
        return WuzzufFailure.unauthorized;
      default:
        return WuzzufFailure.unknown;
    }
  }

  static Future<WuzzufResult<T>> _run<T>(Future<WuzzufResult<T>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != null) {
        final body = e.response?.data;
        return WuzzufResult.failure(
          _failureFor(status),
          body is Map ? body['message']?.toString() : null,
        );
      }
      return const WuzzufResult.failure(WuzzufFailure.network);
    } catch (e) {
      return WuzzufResult.failure(WuzzufFailure.unknown, AppErrorReporter.safeMessage(e));
    }
  }
}
