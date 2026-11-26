import 'dart:convert';

import 'package:app_test/core/services/backend_services/api_service/dio_api_service/shared.dart';
import 'package:app_test/features/services/data/repos/cv_reference_data_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/models/wuzzuf_job_model.dart';
import '../data/repos/wuzzuf_repo.dart';

/// Why the picked CV file was refused.
enum WuzzufCvError { wrongType, tooLarge, unreadable }

/// The apply form of one job. Required: full name, email, phone and the CV file;
/// the rest is optional. The limits mirror the server's, because the server answers any
/// invalid field with a generic 500 and does not say which field is wrong.
class WuzzufApplyController extends ChangeNotifier {
  static const int maxCvBytes = 5 * 1024 * 1024;
  static const List<String> cvExtensions = ['pdf', 'doc', 'docx'];

  final WuzzufJobModel job;

  WuzzufApplyController({required this.job});

  final fullName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final currentJobTitle = TextEditingController();
  final yearsOfExperience = TextEditingController();
  final university = TextEditingController();
  final expectedSalary = TextEditingController();
  final linkedinUrl = TextEditingController();
  final coverLetter = TextEditingController();

  String? gender; // male / female
  DateTime? availableFrom;
  Map<String, dynamic>? nationality;
  Map<String, dynamic>? country;
  Map<String, dynamic>? state;
  WuzzufLookupItem? jobLevel;
  WuzzufLookupItem? specialty;
  WuzzufLookupItem? educationLevel;

  WuzzufLookupsModel lookups = const WuzzufLookupsModel();
  List<Map<String, dynamic>> nationalities = [];
  List<Map<String, dynamic>> countries = [];
  List<Map<String, dynamic>> states = [];

  String? cvFileName;
  Uint8List? cvBytes;
  int? cvSize;

  bool isSubmitting = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    for (final c in [
      fullName,
      email,
      phone,
      currentJobTitle,
      yearsOfExperience,
      university,
      expectedSalary,
      linkedinUrl,
      coverLetter,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> init(BuildContext context) async {
    _prefillFromSavedProfile();
    notifyListeners();

    final lookupsResult = await WuzzufRepo.getLookups(context: context);
    if (lookupsResult.isSuccess && lookupsResult.data != null) lookups = lookupsResult.data!;
    if (!context.mounted) return;
    // The API takes nationality_id from the countries table, and the master server has no
    // nationalities list, so both pickers use the countries.
    countries = await CVReferenceDataService.getCountries(context);
    nationalities = countries;
    _resolvePrefilledIds();
    notifyListeners();
    if (country != null && context.mounted) await _loadStates(context, keepState: true);
  }

  /// Fills the form from the user's cached profile (`US1`) and the CV they built in the
  /// CV generator (`CV_DATA`), so most users only need to attach the file.
  int? _prefillNationalityId;
  int? _prefillCountryId;
  int? _prefillStateId;

  void _prefillFromSavedProfile() {
    try {
      final user = CacheHelper.getString('US1');
      if (user != null && user.isNotEmpty) {
        final map = json.decode(user) as Map<String, dynamic>;
        _setIfEmpty(fullName, map['name']);
        _setIfEmpty(email, map['email']);
        _setIfEmpty(phone, map['phone']);
        _setIfEmpty(currentJobTitle, map['job_title']);
      }
      final cv = CacheHelper.getString('CV_DATA');
      if (cv != null && cv.isNotEmpty) {
        final map = json.decode(cv) as Map<String, dynamic>;
        final personal = map['personal'] is Map ? map['personal'] as Map : const {};
        final contact = map['contact'] is Map ? map['contact'] as Map : const {};
        final jobInfo = (map['jobInfo'] ?? map['job_info']) is Map ? (map['jobInfo'] ?? map['job_info']) as Map : const {};
        _setIfEmpty(fullName, personal['name']);
        _setIfEmpty(email, contact['email']);
        _setIfEmpty(phone, contact['phone']);
        _setIfEmpty(linkedinUrl, contact['linkedin']);
        _setIfEmpty(currentJobTitle, jobInfo['currentJobTitle'] ?? jobInfo['current_job_title']);
        final g = personal['gender']?.toString().toLowerCase();
        if (g == 'male' || g == 'female') gender = g;
        _prefillNationalityId = int.tryParse('${personal['nationalityId'] ?? personal['nationality_id']}');
        _prefillCountryId = int.tryParse('${personal['countryId'] ?? personal['country_id']}');
        _prefillStateId = int.tryParse('${personal['stateId'] ?? personal['state_id']}');
      }
    } catch (e) {
      debugPrint('Wuzzuf prefill failed: $e');
    }
  }

  void _resolvePrefilledIds() {
    Map<String, dynamic>? find(List<Map<String, dynamic>> list, int? id) {
      if (id == null) return null;
      for (final e in list) {
        if ('${e['id']}' == '$id') return e;
      }
      return null;
    }

    nationality ??= find(nationalities, _prefillNationalityId);
    country ??= find(countries, _prefillCountryId);
  }

  void _setIfEmpty(TextEditingController c, dynamic value) {
    final v = value?.toString().trim() ?? '';
    if (c.text.trim().isEmpty && v.isNotEmpty && v != 'null') c.text = v;
  }

  Future<void> _loadStates(BuildContext context, {bool keepState = false}) async {
    final id = int.tryParse('${country?['id']}');
    states = [];
    if (!keepState) state = null;
    notifyListeners();
    if (id == null) return;
    states = await CVReferenceDataService.getStates(context, id);
    if (keepState && state == null && _prefillStateId != null) {
      for (final e in states) {
        if ('${e['id']}' == '$_prefillStateId') state = e;
      }
    }
    notifyListeners();
  }

  void setCountry(BuildContext context, Map<String, dynamic>? value) {
    country = value;
    _loadStates(context);
  }

  void setState(Map<String, dynamic>? value) {
    state = value;
    notifyListeners();
  }

  void setNationality(Map<String, dynamic>? value) {
    nationality = value;
    notifyListeners();
  }

  void setGender(String? value) {
    gender = value;
    notifyListeners();
  }

  void setAvailableFrom(DateTime? value) {
    availableFrom = value;
    notifyListeners();
  }

  void setJobLevel(WuzzufLookupItem? value) {
    jobLevel = value;
    notifyListeners();
  }

  void setSpecialty(WuzzufLookupItem? value) {
    specialty = value;
    notifyListeners();
  }

  void setEducationLevel(WuzzufLookupItem? value) {
    educationLevel = value;
    notifyListeners();
  }

  /// Opens the file picker. Returns the reason when the file is refused, null when accepted
  /// or the user cancelled.
  Future<WuzzufCvError?> pickCv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: cvExtensions,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    final ext = (file.extension ?? file.name.split('.').last).toLowerCase();
    if (!cvExtensions.contains(ext)) return WuzzufCvError.wrongType;
    if (file.size > maxCvBytes) return WuzzufCvError.tooLarge;

    final bytes = file.bytes; // withData: true fills it on every platform
    if (bytes == null || bytes.isEmpty) return WuzzufCvError.unreadable;
    if (bytes.length > maxCvBytes) return WuzzufCvError.tooLarge;

    cvBytes = bytes;
    cvFileName = file.name;
    cvSize = bytes.length;
    notifyListeners();
    return null;
  }

  void removeCv() {
    cvBytes = null;
    cvFileName = null;
    cvSize = null;
    notifyListeners();
  }

  Map<String, dynamic> buildFields() {
    String? d(DateTime? v) => v == null
        ? null
        : '${v.year.toString().padLeft(4, '0')}-${v.month.toString().padLeft(2, '0')}-${v.day.toString().padLeft(2, '0')}';
    return {
      'full_name': fullName.text,
      'email': email.text,
      'phone': phone.text,
      'gender': gender,
      'nationality_id': nationality?['id'],
      'country_id': country?['id'],
      'state_id': state?['id'],
      'current_job_title': currentJobTitle.text,
      'years_of_experience': yearsOfExperience.text,
      'job_level_id': jobLevel?.id,
      'specialty_id': specialty?.id,
      'education_level_id': educationLevel?.id,
      'university': university.text,
      'expected_salary': expectedSalary.text,
      'available_from': d(availableFrom),
      'linkedin_url': linkedinUrl.text,
      'cover_letter': coverLetter.text,
    };
  }

  Future<WuzzufResult<int?>> submit(BuildContext context) async {
    isSubmitting = true;
    notifyListeners();
    final result = await WuzzufRepo.apply(
      context: context,
      jobId: job.id,
      fields: buildFields(),
      cvBytes: cvBytes!,
      cvFileName: cvFileName ?? 'cv.pdf',
    );
    isSubmitting = false;
    if (result.isSuccess || result.failure == WuzzufFailure.alreadyApplied) {
      await WuzzufAppliedJobs.add(job.id);
    }
    notifyListeners();
    return result;
  }

  // ---- Validation (same limits as the server) ----

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static bool isValidEmail(String v) => _emailRegex.hasMatch(v.trim());

  static bool isValidUrl(String v) {
    final uri = Uri.tryParse(v.trim());
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.contains('.');
  }
}

/// Jobs this user already applied to, kept on the device so the Apply button is
/// disabled without waiting for the server's 409. The server is still the source of truth.
abstract class WuzzufAppliedJobs {
  static String get _key {
    var userId = '';
    try {
      final user = CacheHelper.getString('US1');
      if (user != null && user.isNotEmpty) {
        final map = json.decode(user) as Map;
        final data = map['data'] is Map ? map['data'] as Map : map;
        userId = '${data['user_id'] ?? data['id'] ?? data['email'] ?? ''}';
      }
    } catch (_) {}
    return 'wuzzuf_applied_jobs_$userId';
  }

  static Set<int> getAll() {
    try {
      final raw = CacheHelper.getString(_key);
      if (raw == null || raw.isEmpty) return {};
      return (json.decode(raw) as List).map((e) => int.tryParse('$e')).whereType<int>().toSet();
    } catch (_) {
      return {};
    }
  }

  static bool contains(int jobId) => getAll().contains(jobId);

  static Future<void> add(int jobId) async {
    final all = getAll()..add(jobId);
    await CacheHelper.setString(key: _key, value: json.encode(all.toList()));
  }
}
