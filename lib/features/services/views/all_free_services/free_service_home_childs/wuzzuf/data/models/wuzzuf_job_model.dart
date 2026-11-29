/// One item of a Wuzzuf lookup list (job type, level, specialty, education level).
class WuzzufLookupItem {
  final int id;
  final String name;

  const WuzzufLookupItem({required this.id, required this.name});

  factory WuzzufLookupItem.fromJson(Map<String, dynamic> json) => WuzzufLookupItem(
        id: _toInt(json['id']) ?? 0,
        name: (json['name'] ?? json['title'] ?? '').toString(),
      );

  /// Shape used by `SearchableDropdownSheet` (`nameKey: 'title'`).
  Map<String, dynamic> toDropdownMap() => {'id': id, 'title': name};
}

/// `GET /v1/wuzzuf/lookups`.
class WuzzufLookupsModel {
  final List<WuzzufLookupItem> jobTypes;
  final List<WuzzufLookupItem> jobLevels;
  final List<WuzzufLookupItem> specialties;
  final List<WuzzufLookupItem> educationLevels;

  const WuzzufLookupsModel({
    this.jobTypes = const [],
    this.jobLevels = const [],
    this.specialties = const [],
    this.educationLevels = const [],
  });

  factory WuzzufLookupsModel.fromJson(Map<String, dynamic> json) {
    List<WuzzufLookupItem> list(String key) => (json[key] is List)
        ? (json[key] as List)
            .whereType<Map>()
            .map((e) => WuzzufLookupItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const [];
    return WuzzufLookupsModel(
      jobTypes: list('job_types'),
      jobLevels: list('job_levels'),
      specialties: list('specialties'),
      educationLevels: list('education_levels'),
    );
  }
}

/// A published job. The list and the single job return the same fields; the
/// type / level / specialty / country names come as display text, not ids.
class WuzzufJobModel {
  final int id;
  final String title;
  final String? description;
  final String? requirements;
  final String? benefits;
  final int? companyId;
  final String? companyName;
  final String? jobType;
  final String? jobLevel;
  final String? specialty;
  final String? educationLevel;
  final int? experienceFrom;
  final int? experienceTo;
  final String? country;
  final String? state;

  /// `onSite`, `remote` or `hybrid`.
  final String? workPlace;
  final String? nationality;
  final String? gender;
  final DateTime? deadline;
  final DateTime? publishedAt;

  /// The signed-in user already applied to this job (`has_applied` from the API).
  final bool hasApplied;

  const WuzzufJobModel({
    required this.id,
    required this.title,
    this.description,
    this.requirements,
    this.benefits,
    this.companyId,
    this.companyName,
    this.jobType,
    this.jobLevel,
    this.specialty,
    this.educationLevel,
    this.experienceFrom,
    this.experienceTo,
    this.country,
    this.state,
    this.workPlace,
    this.nationality,
    this.gender,
    this.deadline,
    this.publishedAt,
    this.hasApplied = false,
  });

  factory WuzzufJobModel.fromJson(Map<String, dynamic> json) {
    final company = json['company'];
    return WuzzufJobModel(
      id: _toInt(json['id']) ?? 0,
      title: (json['title'] ?? '').toString(),
      description: _text(json['description']),
      requirements: _text(json['requirements']),
      benefits: _text(json['benefits']),
      companyId: company is Map ? _toInt(company['id']) : null,
      companyName: company is Map ? _text(company['title'] ?? company['name']) : _text(company),
      jobType: _text(json['job_type']),
      jobLevel: _text(json['job_level']),
      specialty: _text(json['specialty']),
      educationLevel: _text(json['education_level']),
      experienceFrom: _toInt(json['experience_from']),
      experienceTo: _toInt(json['experience_to']),
      country: _text(json['country']),
      state: _text(json['state']),
      workPlace: _text(json['work_place']),
      nationality: _text(json['nationality']),
      gender: _text(json['gender']),
      deadline: DateTime.tryParse((json['deadline'] ?? '').toString()),
      publishedAt: DateTime.tryParse((json['published_at'] ?? '').toString())?.toLocal(),
      hasApplied: json['has_applied'] == true || '${json['has_applied']}' == '1' || '${json['has_applied']}' == 'true',
    );
  }

  /// The same job marked as applied (right after a sent application, before the next reload).
  WuzzufJobModel copyWithApplied([bool value = true]) => WuzzufJobModel(
        id: id,
        title: title,
        description: description,
        requirements: requirements,
        benefits: benefits,
        companyId: companyId,
        companyName: companyName,
        jobType: jobType,
        jobLevel: jobLevel,
        specialty: specialty,
        educationLevel: educationLevel,
        experienceFrom: experienceFrom,
        experienceTo: experienceTo,
        country: country,
        state: state,
        workPlace: workPlace,
        nationality: nationality,
        gender: gender,
        deadline: deadline,
        publishedAt: publishedAt,
        hasApplied: value,
      );

  /// "Country, State" (Arabic comma in Arabic) or whichever of the two is present.
  String? locationText({bool isArabic = false}) {
    final parts = [country, state].whereType<String>().where((e) => e.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(isArabic ? '، ' : ', ');
  }

  /// The deadline has passed (the server stops accepting applications).
  bool get isExpired {
    if (deadline == null) return false;
    final now = DateTime.now();
    final endOfDeadline = DateTime(deadline!.year, deadline!.month, deadline!.day, 23, 59, 59);
    return now.isAfter(endOfDeadline);
  }
}

/// `GET /v1/wuzzuf/jobs`: one page of jobs + its paging info.
class WuzzufJobsPageModel {
  final List<WuzzufJobModel> jobs;
  final int currentPage;
  final int lastPage;
  final int total;

  const WuzzufJobsPageModel({
    required this.jobs,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory WuzzufJobsPageModel.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] is Map ? Map<String, dynamic>.from(json['meta']) : <String, dynamic>{};
    final data = json['data'] is List ? json['data'] as List : const [];
    return WuzzufJobsPageModel(
      jobs: data
          .whereType<Map>()
          .map((e) => WuzzufJobModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      currentPage: _toInt(meta['current_page']) ?? 1,
      lastPage: _toInt(meta['last_page']) ?? 1,
      total: _toInt(meta['total']) ?? data.length,
    );
  }

  bool get hasMore => currentPage < lastPage;
}

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

String? _text(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty || s == 'null' ? null : s;
}
