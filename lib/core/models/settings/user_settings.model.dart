import 'app_settings_model.dart';

class UserSettingsModel extends AppSettingsModel {
  final int? userId;
  final int? empId;

  /// count od non-seen notifications
  final int? newNotificationCount;
  final String? name;
  final String? email;
  final String? phone;
  final String? jobTitle;
  final DateTime? birthDate;
  final DateTime? emailVerifiedAt;
  final DateTime? phoneVerifiedAt;
  final List<String>? permissions;
  final List<String>? role;
  final String? photo;
  final List<dynamic>? emergencyContacts;
  final dynamic departmentInfo;
  final Map<String, Department>? departments;
  final List<dynamic>? approvalOfSubDepartments;
  final List<dynamic>? isManagerIn;
  final List<dynamic>? isTeamleaderIn;
  final bool? topManagement;
  final bool? isHr;
  final dynamic departmentId;
  final List<String>? profileInfoElements;
  final dynamic jobProfile;
  final dynamic policies;
  final dynamic contracts;
  final dynamic insuranceNumber;
  final dynamic asset;
  final Map<String, dynamic>? avFingerprint;
  final Map<String, dynamic>? avFingerprintLocations;
  final Map<String, dynamic>? allowedFingerprintTypes;
  final String? licenseType;

  UserSettingsModel({
    required super.lastUpdateDate,
    this.userId,
    this.jobTitle,
    this.newNotificationCount,
    this.name,
    this.email,
    this.phone,
    this.birthDate,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    this.permissions,
    this.role,
    this.empId,
    this.photo,
    this.emergencyContacts,
    this.departmentInfo,
    this.departments,
    this.approvalOfSubDepartments,
    this.isManagerIn,
    this.isTeamleaderIn,
    this.topManagement,
    this.isHr,
    this.departmentId,
    this.profileInfoElements,
    this.jobProfile,
    this.policies,
    this.contracts,
    this.insuranceNumber,
    this.asset,
    this.avFingerprint,
    this.avFingerprintLocations,
    this.allowedFingerprintTypes,
    this.licenseType,
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic dateVal) {
      if (dateVal == null) return null;
      try {
        return DateTime.parse(dateVal.toString());
      } catch (e) {
        return null;
      }
    }

    return UserSettingsModel(
      lastUpdateDate: json['last_update_date']?.toString(),
      userId: json['user_id'] as int?,
      empId: json['employee_profile_id'] as int?,
      newNotificationCount: json['new_notification_count'] as int?,
      name: json['name']?.toString(),
      jobTitle: json['job_title']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      birthDate: parseDate(json['birthday']),
      emailVerifiedAt: parseDate(json['email_verified_at']),
      phoneVerifiedAt: parseDate(json['phone_verified_at']),
      permissions: (json['permissions'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      role: (json['role'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      photo: json['photo']?.toString(),
      emergencyContacts: json['emergency_contacts'] as List<dynamic>?,
      departmentInfo: json['department_info'],
      departments: (json["departments"] is Map<String, dynamic>)
          ? (json["departments"] as Map<String, dynamic>).map<String, Department>(
            (key, value) => MapEntry(key, Department.fromJson(value is Map ? Map<String, dynamic>.from(value) : const {})),
      )
          : null,
      approvalOfSubDepartments:
          json['approval_of_sub_departments'] as List<dynamic>?,
      isManagerIn: json['is_manager_in'] as List<dynamic>?,
      isTeamleaderIn: json['is_teamleader_in'] as List<dynamic>?,
      topManagement: json['top_management'] as bool?,
      isHr: json['is_hr'] as bool?,
      departmentId: json['department_id'],
      profileInfoElements: (json['profile_info_elements'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      jobProfile: json['job_profile'],
      policies: json['policies'],
      contracts: json['contracts'],
      insuranceNumber: json['insurance_number'],
      asset: json['asset'],
      avFingerprint: json['av_fingerprint'] as Map<String, dynamic>?,
      avFingerprintLocations:
          json['av_fingerprint_locations'] as Map<String, dynamic>?,
      allowedFingerprintTypes:
          json['allowed_fingerprint_types'] as Map<String, dynamic>?,
      licenseType: json['license_type']?.toString(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    String? formatDate(DateTime? date) {
      return date?.toIso8601String();
    }

    return {
      'last_update_date': lastUpdateDate,
      'user_id': userId,
      'employee_profile_id': empId,
      'new_notification_count': newNotificationCount,
      'name': name,
      'job_title': jobTitle,
      'email': email,
      'phone': phone,
      'birthday': birthDate != null ? formatDate(birthDate) : null,
      'email_verified_at':
          emailVerifiedAt != null ? formatDate(emailVerifiedAt) : null,
      'phone_verified_at':
          phoneVerifiedAt != null ? formatDate(phoneVerifiedAt) : null,
      'permissions': permissions,
      'role': role,
      'photo': photo,
      'emergency_contacts': emergencyContacts,
      'department_info': departmentInfo,
      'departments': departments?.map((key, value) => MapEntry(key, value.toJson())),
      'approval_of_sub_departments': approvalOfSubDepartments,
      'is_manager_in': isManagerIn,
      'is_teamleader_in': isTeamleaderIn,
      'top_management': topManagement,
      'department_id': departmentId,
      'profile_info_elements': profileInfoElements,
      'job_profile': jobProfile,
      'policies': policies,
      'contracts': contracts,
      'insurance_number': insuranceNumber,
      'asset': asset,
      'av_fingerprint': avFingerprint,
      'av_fingerprint_locations': avFingerprintLocations,
      'allowed_fingerprint_types': allowedFingerprintTypes,
      'license_type': licenseType,
    };
  }
}
class Department {
  final String en;
  final String ar;

  Department({required this.en, required this.ar});

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      // A department may have no title yet (en/ar null), so never fail the whole settings parse.
      en: json['en']?.toString() ?? '',
      ar: json['ar']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'en': en,
      'ar': ar,
    };
  }
}
