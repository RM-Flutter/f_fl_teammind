import 'dart:async';

import 'package:app_test/features/services/data/repos/cv_reference_data_service.dart';
import 'package:flutter/material.dart';

import '../data/models/wuzzuf_job_model.dart';
import '../data/repos/wuzzuf_repo.dart';

/// The filters of the jobs list. Every field is optional and they combine.
class WuzzufJobsFilter {
  final WuzzufLookupItem? jobType;
  final WuzzufLookupItem? jobLevel;
  final WuzzufLookupItem? specialty;
  final WuzzufLookupItem? educationLevel;

  /// `onSite`, `remote` or `hybrid`.
  final String? workPlace;
  final Map<String, dynamic>? country;
  final Map<String, dynamic>? state;

  const WuzzufJobsFilter({
    this.jobType,
    this.jobLevel,
    this.specialty,
    this.educationLevel,
    this.workPlace,
    this.country,
    this.state,
  });

  static const empty = WuzzufJobsFilter();

  int get activeCount => [jobType, jobLevel, specialty, educationLevel, workPlace, country, state]
      .where((e) => e != null)
      .length;

  Map<String, dynamic> toQuery() => {
        'job_type_id': jobType?.id,
        'job_level_id': jobLevel?.id,
        'specialty_id': specialty?.id,
        'education_level_id': educationLevel?.id,
        'work_place': workPlace,
        'country_id': country?['id'],
        'state_id': state?['id'],
      };
}

/// Jobs list screen: lookups, search, filters and infinite paging (15 jobs a page).
class WuzzufJobsController extends ChangeNotifier {
  WuzzufLookupsModel lookups = const WuzzufLookupsModel();
  List<Map<String, dynamic>> countries = [];

  final List<WuzzufJobModel> jobs = [];
  WuzzufJobsFilter filter = WuzzufJobsFilter.empty;
  String searchText = '';
  int total = 0;

  bool isLoading = false;
  bool isLoadingMore = false;
  WuzzufFailure? failure;

  int _page = 1;
  bool _hasMore = false;
  int _requestId = 0;
  Timer? _debounce;
  bool _disposed = false;

  bool get hasMore => _hasMore;

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> init(BuildContext context) async {
    unawaited(_loadLookups(context));
    await refresh(context);
  }

  Future<void> _loadLookups(BuildContext context) async {
    final result = await WuzzufRepo.getLookups(context: context);
    if (result.isSuccess && result.data != null) {
      lookups = result.data!;
      notifyListeners();
    }
    if (!context.mounted) return;
    countries = await CVReferenceDataService.getCountries(context);
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> loadStates(BuildContext context, int countryId) {
    return CVReferenceDataService.getStates(context, countryId);
  }

  /// Reloads page 1 with the current search + filters.
  Future<void> refresh(BuildContext context) async {
    final requestId = ++_requestId;
    isLoading = true;
    failure = null;
    notifyListeners();

    final result = await WuzzufRepo.getJobs(context: context, page: 1, filters: _query());
    if (_disposed || requestId != _requestId) return;

    isLoading = false;
    jobs.clear();
    if (result.isSuccess) {
      final page = result.data!;
      jobs.addAll(page.jobs);
      _page = page.currentPage;
      _hasMore = page.hasMore;
      total = page.total;
    } else {
      failure = result.failure;
      _hasMore = false;
      total = 0;
    }
    notifyListeners();
  }

  Future<void> loadMore(BuildContext context) async {
    if (!_hasMore || isLoading || isLoadingMore) return;
    final requestId = _requestId;
    isLoadingMore = true;
    notifyListeners();

    final result = await WuzzufRepo.getJobs(context: context, page: _page + 1, filters: _query());
    if (_disposed || requestId != _requestId) return;

    isLoadingMore = false;
    if (result.isSuccess) {
      final page = result.data!;
      final known = jobs.map((e) => e.id).toSet();
      jobs.addAll(page.jobs.where((e) => !known.contains(e.id)));
      _page = page.currentPage;
      _hasMore = page.hasMore;
      total = page.total;
    }
    notifyListeners();
  }

  /// Search in title and description, sent 500ms after the user stops typing.
  void onSearchChanged(BuildContext context, String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_disposed || value.trim() == searchText) return;
      searchText = value.trim();
      if (context.mounted) refresh(context);
    });
  }

  void applyFilter(BuildContext context, WuzzufJobsFilter newFilter) {
    filter = newFilter;
    refresh(context);
  }

  /// Puts the fresh copy of a job in the list (e.g. `has_applied` after applying).
  void replaceJob(WuzzufJobModel job) {
    final i = jobs.indexWhere((e) => e.id == job.id);
    if (i == -1) return;
    jobs[i] = job;
    notifyListeners();
  }

  /// Removes the job from the list (e.g. it was closed while the user had it open).
  void removeJob(int jobId) {
    jobs.removeWhere((e) => e.id == jobId);
    notifyListeners();
  }

  Map<String, dynamic> _query() => {
        'q': searchText,
        ...filter.toQuery(),
      };
}
