import 'package:app_test/features/proxy_actions/views/proxy_hub_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/smart_card/views/select_smart_card_template_screen.dart';
import 'dart:async';
import 'dart:convert';

import 'package:app_test/core/services/requests_services.dart';
import 'package:app_test/features/company_structure/views/company_structure_tree_screen.dart';
import 'package:app_test/features/complaints/views/add_complaints/add_complain_screen.dart';
import 'package:app_test/features/employee_profiles/details/views/employee_details_screen.dart';
import 'package:app_test/features/employee_profiles/list/views/employees_list_screen.dart';
import 'package:app_test/features/home/views/home_screen.dart';
import 'package:app_test/features/more/notifications/views/notification_screen.dart';
import 'package:app_test/features/payrolls/shared/models/payroll_model.dart';
import 'package:app_test/features/points/controllers/points_controller/points_controller.dart';
import 'package:app_test/features/points/views/fawry/fawry_provider_screen.dart';
import 'package:app_test/features/points/views/points/main_points_layout/points_screen.dart';
import 'package:app_test/features/points/views/points/points_categories/points_categories_screen.dart';
import 'package:app_test/features/points/views/prize/prize_screen.dart';
import 'package:app_test/features/requests/add/views/add_request_screen.dart';
import 'package:app_test/features/approvables_details/views/approvable_details_screen.dart';
import 'package:app_test/features/requests/view_by_ids/views/requests_by_id_screen.dart';
import 'package:app_test/features/requests/calender/views/requests_calendar_screen.dart';
import 'package:app_test/features/requests/main_request_layout/views/requests_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import '../../features/authentication/login/views/login_screen.dart';
import '../../features/tracking/views/screens/live_group_map_screen.dart';
import '../../features/authentication/login/views/update_main_data.dart';
import '../../features/complaints/views/complain_list/complains_screen.dart';
import '../../features/complaints/views/complains_details/complain_details_screen.dart';
import '../../features/complaints/controller/complaints_controller.dart';
import '../../features/evaluation/views/require/evaluation_require_screen.dart';
import '../../features/evaluation/views/main_evaluation_layout/evaluation_screen.dart';
import '../../features/fingerprint/views/widgets/offline/finger_print_offline.dart';
import '../../features/more/notifications/views/widgets/add_notifications/add_notification_screen.dart';
import '../../features/more/team_fingerprint/view/widgets/finger_print_view_screen.dart';
import '../../features/fingerprint/views/finger_print_screen.dart';
import '../../features/main_layout/views/main_layout_screen.dart';
import '../../features/more/about_us/views/about_us_screen.dart';
import '../../features/more/company_structure/company_structure_screen.dart';
import '../../features/more/contact_us/views/contact_us_screen.dart';
import '../../features/more/faqs/views/faq_screen.dart';
import '../../features/more/general_data/views/general_data_screen.dart';
import '../../features/more/language_settings/views/language_setting_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/more/notifications/views/widgets/notifications_list/widgets/notifications_details/notification_details_screen.dart';
import '../../features/more/request_terms/views/request_terms_screen.dart';
import '../../features/more/team_fingerprint/view/team_fingerprint_screen.dart';
import 'package:app_test/features/more/team_today_status/views/team_today_status_screen.dart';
import '../../features/more/update_profile/views/update_password_screen.dart';
import '../../features/assistant/views/assistant_screen.dart';
import '../../features/more/user_device/views/user_devices_screen.dart';
import '../../features/more/ai_connect/views/ai_connect_screen.dart';
import '../../features/more/ai_connect/views/ai_connected_apps_screen.dart';
import '../../features/offline/views/offline_screen.dart';
import '../../features/pages/views/default_details.dart';
import '../../features/pages/views/default_list_page.dart';
import '../../features/pages/views/default_page.dart';
import '../../features/payrolls/payroll_details/views/payroll_details_screen.dart';
import '../../features/payrolls/payroll_list/views/payrolls_list_screen.dart';
import '../../features/personal_profile/views/personal_profile_screen.dart';
import '../../features/rewards_and_penalties/add_rewards/views/add_rewards_and_penalties_screen.dart';
import '../../features/rewards_and_penalties/view_rewards/views/rewards_and_penalties_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/get_team_mind_system/views/about_team_mind_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/get_team_mind_system/views/widgets/youtube_video_player/youtube_video_player_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/cv_generator/views/cv_generator_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_widgets/free_service_more/free_service_more.dart';
import 'package:app_test/features/overtime_requests/models/overtime_request_model.dart';
import 'package:app_test/features/overtime_requests/views/overtime_requests_screen.dart';
import 'package:app_test/features/overtime_requests/views/add_overtime_request_screen.dart';
import 'package:app_test/features/daily_reports/models/daily_report_model.dart';
import 'package:app_test/features/daily_reports/views/daily_reports_list_screen.dart';
import 'package:app_test/features/daily_reports/views/daily_report_details_screen.dart';
import 'package:app_test/features/daily_reports/views/add_edit_daily_report_screen.dart';
import 'package:app_test/features/salary_advance_requests/views/salary_advance_list_screen.dart';
import 'package:app_test/features/salary_advance_requests/views/create_salary_advance_screen.dart';
import 'package:app_test/features/expense_claim_requests/views/expense_claim_list_screen.dart';
import 'package:app_test/features/expense_claim_requests/views/create_expense_claim_screen.dart';
import 'package:app_test/features/commissions/views/commission_list_screen.dart';

import 'package:app_test/features/services/views/all_free_services/free_services_home_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/my_cv/views/my_cv_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/personality_test/views/personality_test_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/premium_templates/views/premium_templates_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/wuzzuf/data/models/wuzzuf_job_model.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/wuzzuf/views/wuzzuf_apply_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/wuzzuf/views/wuzzuf_job_details_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/wuzzuf/views/wuzzuf_jobs_screen.dart';
import 'package:app_test/features/services/views/common_ui/select_template_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/smart_card/views/smart_card_company/smart_card_company_detail_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/smart_card/views/smart_card_profile/smart_card_profile_detail_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/smart_card/views/smart_card_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/smart_card/views/smart_card_company/widgets/update_company_info_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/smart_card/views/smart_card_profile/widgets/update_employee_info_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/cv_generator/views/update_my_info/update_my_info_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/valcation_calc/views/vacation_calc_screen.dart';
import 'package:app_test/features/services/views/all_free_services/free_service_home_childs/get_team_mind_system/views/widgets/youtube_video_player/widgets/youtube_video_player.dart';
import '../../features/splash_and_onboarding/views/onboarding_screen.dart';
import '../../features/splash_and_onboarding/views/splash_screen.dart';
import '../../features/splash_and_onboarding/views/no_access_screen.dart';
import '../../features/splash_and_onboarding/views/suspended_screen.dart';
import '../../features/tasks/views/add/add_task_screen.dart';
import '../../features/tasks/views/edit/edit_task_screen.dart';
import '../../features/tasks/views/details/task_details_screen.dart';
import '../../features/tasks/views/main_tasks_layout/task_screen.dart';
import '../platform/platform_is.dart';
import '../routing/app_router_transitions.dart';
import '../routing/not_found/not_found_screen.dart';
import '../services/app_config_service.dart';
import 'package:flutter/material.dart';

import 'package:app_test/features/cv_hub/views/cv_hub_interviews_screen.dart';
import 'package:app_test/features/cv_hub/views/cv_hub_interview_details_screen.dart';

import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/backend_services/api_service/dio_api_service/shared.dart';
import '../services/telegram_error_service.dart';
import '../widgets/webview_offers.dart';
import 'package:app_test/features/more/files_center/views/files_center_screen.dart';
import 'package:app_test/features/reports/views/reports_catalog_screen.dart';
import 'package:app_test/features/shifts/views/shifts_scheduler_webview_screen.dart';
import 'package:app_test/features/shifts/views/shift_change_requests_screen.dart';
import 'package:app_test/features/shifts/views/add_shift_change_request_screen.dart';

enum AppRoutes {
  reportsCatalog,
  fawryProviderScreen,
  CategoriesprizePointsViewScreen,
  prizePointsViewScreen,
  painterPointsViewScreen,

  home,
  splash,
  onboarding,
  fingerprintView,
  teamFingerprint,
  defaultSinglePage,
  defaultListPage,
  defaultPage,
  defaultPage2,
  generalDataScreen,
  login,
  noAccess,
  webViewMainDataScreen,
  webViewScreen,
  userDevices,
  aiConnect,
  aiConnectedApps,
  mediaCenterYoutubeScreenView,
  offlineScreen,
  complainDetails,
  complainScreen,
  taskDetails,
  qrcodeScreen,
  notification,
  requests2,
  addNotification,
  fingerprint,
  langSettingScreen,
  blog,
  blogDetails,
  employeeFingerprint,
  requests,
  notifications,
  more,
  evaluationScreen,
  evaluationRequireScreen,
  requestsById,
  requestDetails,
  liveGroupMap,
  proxyActions,
  addRequest,
  requestsCalendar,
  employeesList,
  newComplainScreen,
  employeeDetails,
  companyTree,
  updatePassword,
  teamMindAssistant,
  personalProfile,
  payrollsList,
  filesCenter,
  payrollDetails,
  rewardsAndPenalties,
  taskScreen,
  addTaskScreen,
  editTaskScreen,
  addRewardsAndPenalties,
  contactUs,
  faqScreen,
  fingerPrintOffline,
  aboutUsScreen,
  notificationDetails,
  requestTermsScreen,
  freeServicesHome,
  myCVScreen,
  cvGeneratorScreen,
  freeMoreScreen,
  smartCardScreen,
  smartCardCompanyDetailScreen,
  smartCardProfileDetailScreen,
  updateMyInfoScreen,
  updateCompanyInfoScreen,
  updateEmployeeInfoScreen,
  selectTemplateScreen,
  selectSmartCardTemplateScreen,
  premiumTemplatesScreen,
  vacationCalcScreen,
  wuzzufJobsScreen,
  wuzzufJobDetailsScreen,
  wuzzufApplyScreen,
  personalityTestScreen,
  aboutTeamMindScreen,
  youtubeVideoScreen,
  overtimeRequestsScreen,
  overtimeRequestDetailsScreen,
  addOvertimeRequestScreen,
  dailyReportsListScreen,
  dailyReportDetailsScreen,
  addEditDailyReportScreen,
  salaryAdvanceList,
  salaryAdvanceDetails,
  salaryAdvanceCreate,
  expenseClaimList,
  expenseClaimDetails,
  expenseClaimCreate,
  approvableDetails,
  teamTodayStatus,
  instanceSuspended,
  licenceDenied,
  cvHubInterviews,
  cvHubInterviewDetails,
  commissionList,
  shiftsScheduler,
  shiftChangeRequests,
  addShiftChangeRequest,
}

const TestVSync ticker = TestVSync();

class TestVSync implements TickerProvider {
  const TestVSync();
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}

enum NavbarPages { home, requests, fingerprint, page, more }

NavbarPages getNavbarPage({required String currentLocationRoute}) {
  if (currentLocationRoute.contains('requests')) {
    return NavbarPages.requests;
  }
  if (currentLocationRoute.contains('fingerprint')) {
    return NavbarPages.fingerprint;
  }
  if (currentLocationRoute.contains('notifications')) {
    return NavbarPages.page;
  }
  if (currentLocationRoute.contains('more')) {
    return NavbarPages.more;
  }
  return NavbarPages.home;
}

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter goRouter(BuildContext context) {
  // في الويب، لا نستخدم refreshListenable لتجنب refresh مستمر
  // في الموبايل، لا نستخدم ConnectionService في refreshListenable لتجنب refresh عند تغيير الاتصال
  // Offline handling is done via overlay, not navigation
  final refreshListenable = kIsWeb
      ? Listenable.merge([]) // Listenable فارغ في الويب
      : Listenable.merge([]); // ConnectionService removed to prevent router refresh

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/${context.locale.languageCode}/splash-screen',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final appConfigServiceProvider = Provider.of<AppConfigService>(context, listen: false);
      final isLoggedIn = appConfigServiceProvider.isLogin && appConfigServiceProvider.token.isNotEmpty;
      final lang = state.pathParameters['lang'] ?? 'en';
      context.setLocale(Locale(lang));

      // لا نغيّر المسار أثناء الـ splash؛ الـ splash يقرر بنفسه بعد تهيئة الخدمات
      if (state.fullPath?.contains('splash-screen') == true) {
        return null;
      }

      // 🚀 Force splash screen on app start before loading any other screen
      if (!appConfigServiceProvider.hasCompletedSplash && 
          state.fullPath?.contains('offline-screen') != true &&
          state.fullPath?.contains('offline') != true) {
        return '/$lang/splash-screen';
      }

      // 🌐 Offline handling is now done via overlay, no redirect needed
      // The overlay will be shown/hidden by ConnectionService

      if (isLoggedIn && state.fullPath?.contains('login') == true) {
        var update = CacheHelper.getString("update_url");
        if (update != null && update.isNotEmpty && update != "") {
          return '/$lang/webviewMainData';
        }
        // Redirect to splash screen first, then splash will navigate to home
        return '/$lang/splash-screen';
      }

      // قائمة الصفحات المسموح بها للزائر (Visitor)
      final allowedForVisitor = [
        'splash',
        'offline',
        'no-access',
        'freeMoreScreen',
        'onboarding-screen',
        'login',
        'free-services',
        'my-cv',
        'cv-generator',
        'smart-card',
        'smart-card-company-detail',
        'smart-card-profile-detail',
        'update-my-info',
        'update-company-info',
        'update-employee-info',
        'select-template',
        'premium-templates',
        'vacation-calc',
        'wuzzuf-jobs',
        'personality-test',
        'about-team-mind',
      ];

      final isAllowedPage = allowedForVisitor.any((page) =>
      state.fullPath?.contains(page) == true);

      if (!isLoggedIn && !isAllowedPage) {
        return '/$lang/login-screen';
      }
      

      return null;
    },

    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainLayoutScreen(
          key: UniqueKey(),
          currentNavPage: state.fullPath == null
              ? NavbarPages.home
              : getNavbarPage(currentLocationRoute: state.fullPath!),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/:lang',
            parentNavigatorKey: _shellNavigatorKey,
            name: AppRoutes.home.name,
            pageBuilder: (context, state) {
              // Track screen navigation for Sentry
              final screenName = state.uri.path.split('/').last;
              TelegramErrorService.setCurrentScreen(screenName, context: context);

              Offset? begin = state.extra is Offset ? state.extra as Offset : null;
              final lang = state.uri.queryParameters['lang'];
              if (lang != null) {
                final locale = Locale(lang);
                context.setLocale(locale);
              }
              final animationController = AnimationController(
                vsync: ticker,
              );
              // Make sure to dispose the controller after the transition is complete
              animationController.addStatusListener((status) {
                if (status == AnimationStatus.completed ||
                    status == AnimationStatus.dismissed) {
                  animationController.dispose();
                }
              });
              return AppRouterTransitions.slideTransition(
                key: state.pageKey,
                child: const HomeScreen(),
                animation: animationController,
                begin: begin ?? const Offset(1.0, 0.0),
              );
            },
            routes: [
              GoRoute(
                path: 'personal-profile',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.personalProfile.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const PersonalProfileScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'overtime-requests',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.overtimeRequestsScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  return MaterialPage(child: OvertimeRequestsScreen(extra: extra));
                },
              ),
              GoRoute(
                path: 'add-overtime-request',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.addOvertimeRequestScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  final bool isForEmployee = extra?['isForEmployee'] as bool? ?? false;
                  return MaterialPage(child: AddOvertimeRequestScreen(isForEmployee: isForEmployee));
                },
              ),
              GoRoute(
                path: 'overtime-request-details',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.overtimeRequestDetailsScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final request = state.extra is OvertimeRequestModel ? (state.extra as OvertimeRequestModel) : null;
                  final id = request?.id?.toString() ?? state.pathParameters['id'] ?? state.uri.queryParameters['id'] ?? '';
                  return MaterialPage(
                    child: ApprovableDetailsScreen(
                      type: 'overtime',
                      id: id,
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'daily-reports',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.dailyReportsListScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  return MaterialPage(child: DailyReportsListScreen(extra: extra));
                },
              ),
              GoRoute(
                path: 'add-edit-daily-report',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.addEditDailyReportScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final report = state.extra as DailyReportModel?;
                  return MaterialPage(child: AddEditDailyReportScreen(report: report));
                },
              ),
              GoRoute(
                path: 'daily-report-details',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.dailyReportDetailsScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final report = state.extra as DailyReportModel;
                  return MaterialPage(child: DailyReportDetailsScreen(report: report));
                },
              ),
              GoRoute(
                path: 'salary-advance-requests',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.salaryAdvanceList.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  return MaterialPage(child: SalaryAdvanceListScreen(extra: extra));
                },
              ),
              GoRoute(
                path: 'salary-advance-details/:id',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.salaryAdvanceDetails.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final id = state.pathParameters['id'] ?? '';
                  return MaterialPage(
                    child: ApprovableDetailsScreen(
                      type: 'salary_advance',
                      id: id,
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'salary-advance-create',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.salaryAdvanceCreate.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  return const MaterialPage(child: CreateSalaryAdvanceScreen());
                },
              ),
              GoRoute(
                path: 'expense-claim-details/:id',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.expenseClaimDetails.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final id = state.pathParameters['id'] ?? '';
                  return MaterialPage(
                    child: ApprovableDetailsScreen(
                      type: 'employee_expense_claims',
                      id: id,
                    ),
                  );
                },
              ),

              GoRoute(
                path: 'cv-hub-interviews',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.cvHubInterviews.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  return const MaterialPage(child: CvHubInterviewsScreen());
                },
              ),
              GoRoute(
                path: 'cv-hub-interview-details/:id',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.cvHubInterviewDetails.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final id = state.pathParameters['id'] ?? '';
                  return MaterialPage(child: CvHubInterviewDetailsScreen(id: id));
                },
              ),
              GoRoute(
                path: 'commissions',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.commissionList.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  return const MaterialPage(child: CommissionListScreen());
                },
              ),
              GoRoute(
                path: 'expense-claim-requests',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.expenseClaimList.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  return MaterialPage(child: ExpenseClaimListScreen(extra: extra));
                },
              ),
              GoRoute(
                path: 'expense-claim-create',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.expenseClaimCreate.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  return const MaterialPage(child: CreateExpenseClaimScreen());
                },
              ),
              GoRoute(
                path: 'approvable-details/:type/:id',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.approvableDetails.name,
                pageBuilder: (context, state) {
                  final type = state.pathParameters['type'] ?? 'employee_requests';
                  final id = state.pathParameters['id'] ?? '';
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) context.setLocale(Locale(lang));
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  final autoOpenAction = extra?['autoOpenAction'] as AutoOpenAction? ?? AutoOpenAction.none;
                  return MaterialPage(
                    child: ApprovableDetailsScreen(
                      type: type,
                      id: id,
                      autoOpenAction: autoOpenAction,
                    ),
                  );
                },
              )
            ],
          ),
          GoRoute(
            path: '/:lang/default-page2/:type',
            parentNavigatorKey: _shellNavigatorKey,
            name: AppRoutes.defaultPage2.name,
            pageBuilder: (context, state) {
              Offset? begin = state.extra is Offset ? state.extra as Offset : null;
              final lang = state.uri.queryParameters['lang'];
              final type = state.pathParameters['type'] ?? '';

              if (lang != null) {
                final locale = Locale(lang);
                context.setLocale(locale);
              }
              final animationController = AnimationController(
                vsync: ticker,
              );
              // Make sure to dispose the controller after the transition is complete
              animationController.addStatusListener((status) {
                if (status == AnimationStatus.completed ||
                    status == AnimationStatus.dismissed) {
                  animationController.dispose();
                }
              });
              return AppRouterTransitions.slideTransition(
                key: state.pageKey,
                child: DefaultPage(type),
                animation: animationController,
                begin: begin ?? const Offset(1.0, 0.0),
              );
            },
          ),
          GoRoute(
            path: '/:lang/requests/:type',
            parentNavigatorKey: _shellNavigatorKey,
            name: AppRoutes.requests.name,
            pageBuilder: (context, state) {
              GetRequestsTypes? requestType =
              RequestsServices.getRequestTypeFromString(
                  reqTypeString: state.pathParameters['type']);
              final animationController = AnimationController(
                vsync: ticker,
              );
              // Make sure to dispose the controller after the transition is complete
              animationController.addStatusListener((status) {
                if (status == AnimationStatus.completed ||
                    status == AnimationStatus.dismissed) {
                  animationController.dispose();
                }
              });
              return AppRouterTransitions.slideTransition(
                key: state.pageKey,
                child: RequestsScreen(
                  requestsType: requestType,
                ),
                animation: animationController,
                begin: const Offset(1.0, 0.0),
              );
            },
            routes: [
              GoRoute(
                path: 'requests2',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.requests2.name,
                pageBuilder: (context, state) {
                  GetRequestsTypes? requestType =
                  RequestsServices.getRequestTypeFromString(
                      reqTypeString: state.pathParameters['type']);
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: RequestsScreen(
                      requestsType: requestType,
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'requests-calendar',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.requestsCalendar.name,
                pageBuilder: (context, state) {
                  GetRequestsTypes? requestType =
                  RequestsServices.getRequestTypeFromString(
                      reqTypeString: state.pathParameters['type']);
                  List requests = state.extra != null ? state.extra as List : [];
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: RequestsCalendarScreen(
                      requestType: requestType,
                      requests: requests,
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'add-new-request',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.addRequest.name,
                pageBuilder: (context, state) {
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const AddRequestScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'requests-by-id/:id',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.requestsById.name,
                pageBuilder: (context, state) {
                  final extra = state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : null;
                  Offset? begin = (extra != null && extra['offset'] is Offset) ? extra['offset'] as Offset : null;
                  String? userId = extra?['userId'] as String?;
                  String? id = state.pathParameters['id'];
                  final type = state.pathParameters['type'] ?? '';
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: RequestsByTypeIdScreen(
                      requestTypeId: id!,
                      employeeId: userId,
                      type: type,
                    ),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'request-details/:id',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.requestDetails.name,
                pageBuilder: (context, state) {
                  final rawType = state.pathParameters['type'] ?? '';
                  final id = state.pathParameters['id'] ?? '';
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  String apiType = 'employee_requests';
                  if (rawType == 'salary_advance') apiType = 'salary_advance';
                  if (rawType == 'expense_claims') apiType = 'expense_claims';
                  if (rawType == 'overtime') apiType = 'overtime';

                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: ApprovableDetailsScreen(
                      type: apiType,
                      id: id,
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
            ],
          ),
          GoRoute(
              path: '/:lang/fingerprint',
              parentNavigatorKey: _shellNavigatorKey,
              name: AppRoutes.fingerprint.name,
              pageBuilder: (context, state) {
                // Offset? begin =
                //     (state.extra as Map<String, dynamic>)['offset'] as Offset?;
                // String? employeeName = (state.extra
                //     as Map<String, dynamic>)['employeeName'] as String?;
                // String? employeeId = (state.extra
                //     as Map<String, dynamic>)['employeeId'] as String?;
                final lang = state.uri.queryParameters['lang'];
                if (lang != null) {
                  final locale = Locale(lang);
                  context.setLocale(locale);
                }
                final animationController = AnimationController(
                  vsync: ticker,
                );
                // Make sure to dispose the controller after the transition is complete
                animationController.addStatusListener((status) {
                  if (status == AnimationStatus.completed ||
                      status == AnimationStatus.dismissed) {
                    animationController.dispose();
                  }
                });
                return AppRouterTransitions.slideTransition(
                  key: state.pageKey,
                  child: const FingerprintScreen(),
                  animation: animationController,
                  begin: const Offset(1.0, 0.0),
                );
              },
              routes: [
                GoRoute(
                  path: 'fingerprint-offline',
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoutes.fingerPrintOffline.name,
                  pageBuilder: (context, state) {
                    Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                    final animationController = AnimationController(
                      vsync: ticker,
                    );
                    // Make sure to dispose the controller after the transition is complete
                    animationController.addStatusListener((status) {
                      if (status == AnimationStatus.completed ||
                          status == AnimationStatus.dismissed) {
                        animationController.dispose();
                      }
                    });
                    return AppRouterTransitions.slideTransition(
                      key: state.pageKey,
                      child: const FingerPrintOffline(),
                      animation: animationController,
                      begin: begin ?? const Offset(1.0, 0.0),
                    );
                  },
                ),
              ]
          ),
          GoRoute(
            path: '/:lang/notifications',
            parentNavigatorKey: _shellNavigatorKey,
            name: AppRoutes.notifications.name,
            pageBuilder: (context, state) {
              Offset? begin = state.extra is Offset ? state.extra as Offset : null;
              final animationController = AnimationController(
                vsync: ticker,
              );
              // Make sure to dispose the controller after the transition is complete
              animationController.addStatusListener((status) {
                if (status == AnimationStatus.completed ||
                    status == AnimationStatus.dismissed) {
                  animationController.dispose();
                }
              });
              CacheHelper.deleteData(key: "value");
              return AppRouterTransitions.slideTransition(
                key: state.pageKey,
                child: NotificationScreen(false),
                animation: animationController,
                begin: begin ?? const Offset(1.0, 0.0),
              );
            },
          ),
          GoRoute(
            path: '/:lang/more',
            parentNavigatorKey: _shellNavigatorKey,
            name: AppRoutes.more.name,
            pageBuilder: (context, state) {
              Offset? begin = state.extra is Offset ? state.extra as Offset : null;
              final animationController = AnimationController(
                vsync: ticker,
              );
              // Make sure to dispose the controller after the transition is complete
              animationController.addStatusListener((status) {
                if (status == AnimationStatus.completed ||
                    status == AnimationStatus.dismissed) {
                  animationController.dispose();
                }
              });
              return AppRouterTransitions.slideTransition(
                key: state.pageKey,
                child: const MoreScreen(),
                animation: animationController,
                begin: begin ?? const Offset(1.0, 0.0),
              );
            },
            routes: [
              GoRoute(
                path: 'general-data-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.generalDataScreen.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];

                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: GeneralDataScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'fingerprintView/:id/:name',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.fingerprintView.name,
                pageBuilder: (context, state) {
                  // Offset? begin =
                  //     (state.extra as Map<String, dynamic>)['offset'] as Offset?;
                  // String? employeeName = (state.extra
                  //     as Map<String, dynamic>)['employeeName'] as String?;
                  // String? employeeId = (state.extra
                  //     as Map<String, dynamic>)['employeeId'] as String?;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final id = state.pathParameters['id'] ?? "";
                  final name = state.pathParameters['name'] ?? "";
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: FingerPrintViewScreen(empId: id,empName: name,),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'webview',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.webViewScreen.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
// Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const WebViewStack(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'teamFingerprint',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.teamFingerprint.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
// Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const TeamFingerprintScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'teamTodayStatus',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.teamTodayStatus.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const TeamTodayStatusScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'shiftsScheduler',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.shiftsScheduler.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const ShiftsSchedulerWebViewScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'shiftChangeRequests',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.shiftChangeRequests.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final extraMap = state.extra is Map<String, dynamic>
                      ? state.extra as Map<String, dynamic>
                      : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: ShiftChangeRequestsScreen(extra: extraMap),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'addShiftChangeRequest',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.addShiftChangeRequest.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const AddShiftChangeRequestScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'liveGroupMap',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.liveGroupMap.name,
                pageBuilder: (context, state) {
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const LiveGroupMapScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'proxyActions',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.proxyActions.name,
                pageBuilder: (context, state) {
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: ProxyHubScreen(
                      mode: state.extra is Map
                          ? (state.extra as Map)['mode']?.toString()
                          : null,
                      autoStart: state.extra is Map
                          ? (state.extra as Map)['autoStart']?.toString()
                          : null,
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'update-password',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.updatePassword.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const UpdatePasswordScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'team-mind-assistant',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.teamMindAssistant.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const AssistantScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'about-us-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.aboutUsScreen.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const AboutUsScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'faq-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.faqScreen.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const FaqScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'request-terms-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.requestTermsScreen.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const RequestTermsScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'contact-us',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.contactUs.name,
                pageBuilder: (context, state) {
                  // Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child:  const ContactScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'free-services-home',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.freeServicesHome.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const FreeServicesHomeScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'my-cv',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.myCVScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const MyCVScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'free_more',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.freeMoreScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const FreeServiceMoreScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'cv-generator',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.cvGeneratorScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const CVGeneratorScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'smart-card',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.smartCardScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const SmartCardScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'smart-card-company-detail',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.smartCardCompanyDetailScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final company = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: SmartCardCompanyDetailScreen(company: company ?? {}),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'update-my-info',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.updateMyInfoScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const UpdateMyInfoScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'update-company-info',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.updateCompanyInfoScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final company = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: UpdateCompanyInfoScreen(company: company ?? {}),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'smart-card-profile-detail',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.smartCardProfileDetailScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : {};
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: SmartCardProfileDetailScreen(
                      employee: extra['employee'] as Map<String, dynamic>? ?? {},
                      isPersonal: extra['isPersonal'] as bool? ?? false,
                      companyId: extra['companyId'] as int?,
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'update-employee-info',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.updateEmployeeInfoScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : {};
                  
                  final isPersonalQ = state.uri.queryParameters['isPersonal'] == 'true';
                  final companyIdQ = int.tryParse(state.uri.queryParameters['companyId'] ?? '');
                  final employeeIdQ = int.tryParse(state.uri.queryParameters['employeeId'] ?? '');
                  
                  final isPersonal = extra['isPersonal'] as bool? ?? isPersonalQ;
                  final companyId = extra['companyId'] as int? ?? companyIdQ;
                  
                  Map<String, dynamic> employee = extra['employee'] as Map<String, dynamic>? ?? {};
                  if (employee.isEmpty && employeeIdQ != null) {
                    employee = {'id': employeeIdQ};
                  }
                  
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: UpdateEmployeeInfoScreen(
                      employee: employee,
                      isPersonal: isPersonal,
                      companyId: companyId,
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'select-template',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.selectTemplateScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const SelectTemplateScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'select-smart-card-template',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.selectSmartCardTemplateScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final isPersonal = state.uri.queryParameters['isPersonal'] == 'true';
                  final companyId = int.tryParse(state.uri.queryParameters['companyId'] ?? '');
                  // Extract optional pre-selection data passed via `extra`
                  final extra = state.extra as Map<String, dynamic>?;
                  final initialTemplateId = extra?['initialTemplateId'] as int?;
                  final initialTemplateData = extra?['initialTemplateData'] as Map<String, dynamic>?;
                  return MaterialPage(
                    key: state.pageKey,
                    child: SelectSmartCardTemplateScreen(
                      isPersonal: isPersonal,
                      companyId: companyId,
                      initialTemplateId: initialTemplateId,
                      initialTemplateData: initialTemplateData,
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'premium-templates',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.premiumTemplatesScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const PremiumTemplatesScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'wuzzuf-jobs',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.wuzzufJobsScreen.name,
                pageBuilder: (context, state) => MaterialPage(
                  key: state.pageKey,
                  child: const WuzzufJobsScreen(),
                ),
              ),
              GoRoute(
                path: 'wuzzuf-job-details',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.wuzzufJobDetailsScreen.name,
                pageBuilder: (context, state) {
                  final job = state.extra is WuzzufJobModel ? state.extra as WuzzufJobModel : null;
                  final jobId = job?.id ?? int.tryParse(state.uri.queryParameters['id'] ?? '') ?? 0;
                  return MaterialPage(
                    key: state.pageKey,
                    child: WuzzufJobDetailsScreen(jobId: jobId, initialJob: job),
                  );
                },
              ),
              GoRoute(
                path: 'wuzzuf-apply',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.wuzzufApplyScreen.name,
                // Opened without its job (e.g. a browser refresh), or for a job this user
                // already applied to: go back to the jobs list.
                redirect: (context, state) => state.extra is WuzzufJobModel &&
                        !(state.extra as WuzzufJobModel).hasApplied
                    ? null
                    : state.namedLocation(AppRoutes.wuzzufJobsScreen.name,
                        pathParameters: {'lang': state.pathParameters['lang'] ?? 'en'}),
                pageBuilder: (context, state) => MaterialPage(
                  key: state.pageKey,
                  child: WuzzufApplyScreen(job: state.extra as WuzzufJobModel),
                ),
              ),
              GoRoute(
                path: 'vacation-calc',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.vacationCalcScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const VacationCalcScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'personality-test',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.personalityTestScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const PersonalityTestScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                  path: 'about-team-mind',
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoutes.aboutTeamMindScreen.name,
                  pageBuilder: (context, state) {
                    final lang = state.uri.queryParameters['lang'];
                    if (lang != null) {
                      final locale = Locale(lang);
                      context.setLocale(locale);
                    }
                    final animationController = AnimationController(
                      vsync: ticker,
                    );
                    animationController.addStatusListener((status) {
                      if (status == AnimationStatus.completed ||
                          status == AnimationStatus.dismissed) {
                        animationController.dispose();
                      }
                    });
                    return AppRouterTransitions.slideTransition(
                      key: state.pageKey,
                      child: const AboutTeamMindScreen(),
                      animation: animationController,
                      begin: const Offset(1.0, 0.0),
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'mediaCenterYoutubeScreenView/:url',
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.mediaCenterYoutubeScreenView.name,
                      pageBuilder: (context, state) {
                        Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                        final lang = state.uri.queryParameters['lang'];
                        final String url = Uri.decodeComponent(state.pathParameters['url']!);
                        if (lang != null) {
                          final locale = Locale(lang);
                          context.setLocale(locale);
                        }
                        final animationController = AnimationController(
                          vsync: ticker,
                        );
                        // Make sure to dispose the controller after the transition is complete
                        animationController.addStatusListener((status) {
                          if (status == AnimationStatus.completed ||
                              status == AnimationStatus.dismissed) {
                            animationController.dispose();
                          }
                        });
                        return AppRouterTransitions.slideTransition(
                          key: state.pageKey,
                          child: YouTubeVideoPlayer(videoUrl: url,),
                          animation: animationController,
                          begin: begin ?? const Offset(1.0, 0.0),
                        );
                      },

                    ),
                  ]
              ),
              GoRoute(
                path: 'youtube-video/:url',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.youtubeVideoScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.uri.queryParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final url = Uri.decodeComponent(state.pathParameters['url']!);
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: YoutubeVideoPlayerScreen(videoUrl: url),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'company-tree',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.companyTree.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const CompanyStructureTreeScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'files-center',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.filesCenter.name,
                pageBuilder: (context, state) {
                  final animationController = AnimationController(vsync: ticker);
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const FilesCenterScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'reports-catalog',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.reportsCatalog.name,
                pageBuilder: (context, state) {
                  final animationController = AnimationController(vsync: ticker);
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const ReportsCatalogScreen(),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                path: 'evaluation-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.evaluationScreen.name,
                pageBuilder: (context, state) {
                  var jsonString;
                  var gCache;
                  jsonString = CacheHelper.getString("US1");
                  if (jsonString != null && jsonString.isNotEmpty && jsonString != "") {
                    gCache = json.decode(jsonString) as Map<String, dynamic>; // Convert String back to JSON
                  }
                  print("ID CACHE IS --> ${CacheHelper.getInt("id").toString()}");
                  final extra = state.extra is Map ? state.extra as Map<String, dynamic> : null;
                  final empId = extra?["empId"] ?? gCache['employee_profile_id'].toString();
                  final empName = extra?["empName"] as String?;
                  final begin = (extra != null && extra["begin"] is Offset) ? extra["begin"] as Offset : const Offset(1.0, 0.0);
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: EvaluationScreen(empId: empId, empName: empName),
                    animation: animationController,
                    begin: begin,
                  );
                },
              ),
              GoRoute(
                path: 'evaluation-require-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.evaluationRequireScreen.name,
                pageBuilder: (context, state) {
                  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: const EvaluationRequireScreen(),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
              ),
              GoRoute(
                  path: 'task-screen',
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoutes.taskScreen.name,
                  pageBuilder: (context, state) {
                    Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                    final animationController = AnimationController(
                      vsync: ticker,
                    );
                    // Make sure to dispose the controller after the transition is complete
                    animationController.addStatusListener((status) {
                      if (status == AnimationStatus.completed ||
                          status == AnimationStatus.dismissed) {
                        animationController.dispose();
                      }
                    });
                    return AppRouterTransitions.slideTransition(
                      key: state.pageKey,
                      child: const TaskScreen(),
                      animation: animationController,
                      begin: begin ?? const Offset(1.0, 0.0),
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'add-new-task',
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.addTaskScreen.name,
                      pageBuilder: (context, state) {
                        final animationController = AnimationController(
                          vsync: ticker,
                        );
                        // Make sure to dispose the controller after the transition is complete
                        animationController.addStatusListener((status) {
                          if (status == AnimationStatus.completed ||
                              status == AnimationStatus.dismissed) {
                            animationController.dispose();
                          }
                        });
                        return AppRouterTransitions.slideTransition(
                          key: state.pageKey,
                          child: const AddTaskScreen(),
                          animation: animationController,
                          begin: const Offset(1.0, 0.0),
                        );
                      },
                    ),
                    GoRoute(
                      path: 'edit-new-tas/:id',
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.editTaskScreen.name,
                      pageBuilder: (context, state) {
                        final id = state.pathParameters['id'] ?? '';
                        final animationController = AnimationController(
                          vsync: ticker,
                        );
                        // Make sure to dispose the controller after the transition is complete
                        animationController.addStatusListener((status) {
                          if (status == AnimationStatus.completed ||
                              status == AnimationStatus.dismissed) {
                            animationController.dispose();
                          }
                        });
                        return AppRouterTransitions.slideTransition(
                          key: state.pageKey,
                          child: EditTaskScreen(id: id,),
                          animation: animationController,
                          begin: const Offset(1.0, 0.0),
                        );
                      },
                    ),
                    GoRoute(
                      path: 'task-details/:id',
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.taskDetails.name,
                      pageBuilder: (context, state) {
                        final id = state.pathParameters['id'] ?? '';
                        final animationController = AnimationController(
                          vsync: ticker,
                        );
                        // Make sure to dispose the controller after the transition is complete
                        animationController.addStatusListener((status) {
                          if (status == AnimationStatus.completed ||
                              status == AnimationStatus.dismissed) {
                            animationController.dispose();
                          }
                        });
                        return AppRouterTransitions.slideTransition(
                          key: state.pageKey,
                          child: TaskDetailsScreen(id: id,),
                          animation: animationController,
                          begin: const Offset(1.0, 0.0),
                        );
                      },
                    ),
                  ]
              ),
              GoRoute(
                path: 'rewards-and-penalties-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.rewardsAndPenalties.name,
                pageBuilder: (context, state) {
                  final extra = state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : null;
                  Offset? begin = (extra != null && extra['offset'] is Offset) ? extra['offset'] as Offset : null;
                  String? employeeName = extra?['employeeName'] as String?;
                  String? employeeId = extra?['employeeId'] as String?;
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  // Make sure to dispose the controller after the transition is complete
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: RewardsAndPenaltiesScreen(
                      empId: employeeId,
                      empName: employeeName,
                    ),
                    animation: animationController,
                    begin: begin ?? const Offset(1.0, 0.0),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'add-rewards-and-penalties-screen',
                    parentNavigatorKey: rootNavigatorKey,
                    name: AppRoutes.addRewardsAndPenalties.name,
                    pageBuilder: (context, state) {
                      final animationController = AnimationController(
                        vsync: ticker,
                      );
                      // Make sure to dispose the controller after the transition is complete
                      animationController.addStatusListener((status) {
                        if (status == AnimationStatus.completed ||
                            status == AnimationStatus.dismissed) {
                          animationController.dispose();
                        }
                      });
                      return AppRouterTransitions.slideTransition(
                        key: state.pageKey,
                        child: const AddRewardAndPenaltyScreen(),
                        animation: animationController,
                        begin: const Offset(1.0, 0.0),
                      );
                    },
                  ),
                ],
              ),
              GoRoute(
                  path: 'complainScreen',
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoutes.complainScreen.name,
                  pageBuilder: (context, state) {
                    Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                    final lang = state.uri.queryParameters['lang'];
                    if (lang != null) {
                      final locale = Locale(lang);
                      context.setLocale(locale);
                    }
                    final animationController = AnimationController(
                      vsync: ticker,
                    );
                    // Make sure to dispose the controller after the transition is complete
                    animationController.addStatusListener((status) {
                      if (status == AnimationStatus.completed ||
                          status == AnimationStatus.dismissed) {
                        animationController.dispose();
                      }
                    });
                    return AppRouterTransitions.slideTransition(
                      key: state.pageKey,
                      child: ChangeNotifierProvider(
                        create: (_) => ComplaintsController(),
                        child: const ComplainScreen(),
                      ),
                      animation: animationController,
                      begin: begin ?? const Offset(1.0, 0.0),
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'complainDetailsScreen/:id/:type',
                      parentNavigatorKey: rootNavigatorKey,
                      name: AppRoutes.complainDetails.name,
                      pageBuilder: (context, state) {
                        Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                        final lang = state.uri.queryParameters['lang'];
                        final id = state.pathParameters['id'] ?? '';
                        final type = state.pathParameters['type'] ?? '';
                        if (lang != null) {
                          final locale = Locale(lang);
                          context.setLocale(locale);
                        }
                        final animationController = AnimationController(
                          vsync: ticker,
                        );
                        // Make sure to dispose the controller after the transition is complete
                        animationController.addStatusListener((status) {
                          if (status == AnimationStatus.completed ||
                              status == AnimationStatus.dismissed) {
                            animationController.dispose();
                          }
                        });
                        return AppRouterTransitions.slideTransition(
                          key: state.pageKey,
                          child: ComplainDetailsScreen(id : id, type: type,),
                          animation: animationController,
                          begin: begin ?? const Offset(1.0, 0.0),
                        );
                      },
                    ),
                  ]
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/:lang/webview',
        name: 'webview',
        builder: (context, state) {
          final link = state.extra as String;
          return WebViewStackOffers(link);
        },
      ),

      GoRoute(
        path: '/:lang/payrolls-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.payrollsList.name,
        pageBuilder: (context, state) {
          final extra = state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : null;
          Offset? begin = (extra != null && extra['offset'] is Offset) ? extra['offset'] as Offset : null;
          String? employeeName = extra?['employeeName'] as String?;
          String? employeeId = extra?['employeeId'] as String?;
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: PayrollsListScreen(
              empId: employeeId,
              empName: employeeName,
            ),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
        routes: [
          GoRoute(
            path: 'payroll-details',
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoutes.payrollDetails.name,
            pageBuilder: (context, state) {
              PayrollModel? payroll = state.extra as PayrollModel;
              final animationController = AnimationController(
                vsync: ticker,
              );
              // Make sure to dispose the controller after the transition is complete
              animationController.addStatusListener((status) {
                if (status == AnimationStatus.completed ||
                    status == AnimationStatus.dismissed) {
                  animationController.dispose();
                }
              });
              return AppRouterTransitions.slideTransition(
                key: state.pageKey,
                child: PayrollDetailsScreen(payroll: payroll),
                animation: animationController,
                begin: const Offset(1.0, 0.0),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/:lang/employee-fingerprint/:employeeId',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.employeeFingerprint.name,
        pageBuilder: (context, state) {
          String? employeeId = state.pathParameters["employeeId"];
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: FingerprintScreen(
              empId: employeeId,
            ),
            animation: animationController,
            begin: const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
          path: '/:lang/employees-list',
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.employeesList.name,
          pageBuilder: (context, state) {
            Offset? begin = state.extra is Offset ? state.extra as Offset : null;
            final animationController = AnimationController(
              vsync: ticker,
            );
            // Make sure to dispose the controller after the transition is complete
            animationController.addStatusListener((status) {
              if (status == AnimationStatus.completed ||
                  status == AnimationStatus.dismissed) {
                animationController.dispose();
              }
            });
            return AppRouterTransitions.slideTransition(
              key: state.pageKey,
              child: const EmployeesListScreen(),
              animation: animationController,
              begin: begin ?? const Offset(1.0, 0.0),
            );
          },
          routes: [
            GoRoute(
              path: 'employee-details/:id',
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoutes.employeeDetails.name,
              pageBuilder: (context, state) {
                final id = state.pathParameters['id'] ?? '';
                final animationController = AnimationController(
                  vsync: ticker,
                );
                // Make sure to dispose the controller after the transition is complete
                animationController.addStatusListener((status) {
                  if (status == AnimationStatus.completed ||
                      status == AnimationStatus.dismissed) {
                    animationController.dispose();
                  }
                });
                return AppRouterTransitions.slideTransition(
                  key: state.pageKey,
                  child: EmployeeDetailsScreen(
                    id: id,
                  ),
                  animation: animationController,
                  begin: const Offset(1.0, 0.0),
                );
              },
            ),
          ]),
      GoRoute(
        path: '/:lang/splash-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.splash.name,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/:lang/lang-setting-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.langSettingScreen.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: LangSettingScreens(),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
          path: '/:lang/notification-screen',
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.notification.name,
          builder: (context, state) => NotificationScreen(true),
          routes: [
            GoRoute(
              path: 'add-notification',
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoutes.addNotification.name,
              pageBuilder: (context, state) {
                Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                final lang = state.uri.queryParameters['lang'];
                if (lang != null) {
                  final locale = Locale(lang);
                  context.setLocale(locale);
                }
                final animationController = AnimationController(
                  vsync: ticker,
                );
                animationController.addStatusListener((status) {
                  if (status == AnimationStatus.completed ||
                      status == AnimationStatus.dismissed) {
                    animationController.dispose();
                  }
                });
                return AppRouterTransitions.slideTransition(
                  key: state.pageKey,
                  child: const AddNotificationScreen(),
                  animation: animationController,
                  begin: begin ?? const Offset(1.0, 0.0),
                );
              },
            ),
          ]
      ),
      GoRoute(
        path: '/:lang/notification-details-screen/:id',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.notificationDetails.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          final id = state.pathParameters['id'] ?? '';

          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: NotificationDetailsScreen(
              id: id,
            ),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/default-page/:type',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.defaultPage.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          final type = state.pathParameters['type'] ?? '';

          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: DefaultPage(type),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/default-list-page/:type',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.defaultListPage.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          final type = state.pathParameters['type'] ?? '';
          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: DefaultListPage(type: type,),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/default-single-page/:type/:id',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.defaultSinglePage.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          final type = state.pathParameters['type'] ?? '';
          final id = state.pathParameters['id'] ?? '';
          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: DefaultDetails(type: type, id: id,),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/userDevices-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.userDevices.name,
        builder: (context, state) => const UserDeviceScreen(),
      ),
      GoRoute(
        path: '/:lang/ai-connect-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.aiConnect.name,
        builder: (context, state) => const AiConnectScreen(),
      ),
      GoRoute(
        path: '/:lang/ai-connected-apps-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.aiConnectedApps.name,
        builder: (context, state) => const AiConnectedAppsScreen(),
      ),
      GoRoute(
        path: '/:lang/blog_details/:title/:type/:id',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.blogDetails.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          final id = Uri.decodeComponent(state.pathParameters['id'] ?? '');
          final type = state.pathParameters['type'] ?? '';
          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: DefaultDetails(
              id: id,
              type: type,
            ),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/newComplainsScreen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.newComplainScreen.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: ChangeNotifierProvider(
              create: (_) => ComplaintsController(),
              child: NewComplainScreen(
                initialSubject: (state.extra is Map) ? (state.extra as Map<String, dynamic>)['initialSubject'] : null,
                initialDetails: (state.extra is Map) ? (state.extra as Map<String, dynamic>)['initialDetails'] : null,
              ),
            ),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/onboarding-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.onboarding.name,
        pageBuilder: (context, state) {
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: const OnBoardingScreen(),
            animation: animationController,
            begin: const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/login-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.login.name,
        pageBuilder: (context, state) {
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: const LoginScreen(),
            animation: animationController,
            begin: const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/noAccess-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.noAccess.name,
        pageBuilder: (context, state) {
          final animationController = AnimationController(
            vsync: ticker,
          );
          // Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: const NoAccessScreen(),
            animation: animationController,
            begin: const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
        path: '/:lang/instance-suspended',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.instanceSuspended.name,
        pageBuilder: (context, state) {
          final errorMessage = state.extra as String?;
          return MaterialPage(
            child: SuspendedScreen(
              errorType: SuspendedErrorType.instanceSuspended,
              errorMessage: errorMessage,
            ),
          );
        },
      ),
      GoRoute(
        path: '/:lang/licence-denied',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.licenceDenied.name,
        pageBuilder: (context, state) {
          final errorMessage = state.extra as String?;
          return MaterialPage(
            child: SuspendedScreen(
              errorType: SuspendedErrorType.licenceDenied,
              errorMessage: errorMessage,
            ),
          );
        },
      ),
      GoRoute(
        path: '/:lang/offline-screen',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.offlineScreen.name,
        builder: (context, state) => const OfflineScreen(),
      ),
      GoRoute(
        path: '/:lang/webviewMainData',
        parentNavigatorKey: rootNavigatorKey,
        name: AppRoutes.webViewMainDataScreen.name,
        pageBuilder: (context, state) {
          Offset? begin = state.extra is Offset ? state.extra as Offset : null;
          final lang = state.uri.queryParameters['lang'];
          if (lang != null) {
            final locale = Locale(lang);
            context.setLocale(locale);
          }
          final animationController = AnimationController(
            vsync: ticker,
          );
// Make sure to dispose the controller after the transition is complete
          animationController.addStatusListener((status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              animationController.dispose();
            }
          });
          return AppRouterTransitions.slideTransition(
            key: state.pageKey,
            child: WebViewStackMainData(),
            animation: animationController,
            begin: begin ?? const Offset(1.0, 0.0),
          );
        },
      ),
      GoRoute(
          path: '/:lang/painters-point-screen',
          parentNavigatorKey: rootNavigatorKey,
          name: AppRoutes.painterPointsViewScreen.name,
          pageBuilder: (context, state) {
            final lang = state.pathParameters['lang'];
            if (lang != null) {
              final locale = Locale(lang);
              context.setLocale(locale);
            }
            final animationController = AnimationController(
              vsync: ticker,
            );
            animationController.addStatusListener((status) {
              if (status == AnimationStatus.completed ||
                  status == AnimationStatus.dismissed) {
                animationController.dispose();
              }
            });
            return AppRouterTransitions.slideTransition(
              key: state.pageKey,
              child: PointsScreen(arrow: true,),
              animation: animationController,
              begin: const Offset(1.0, 0.0),
            );
          },
          routes: [
            GoRoute(
                path: 'prize-point-screen/:id',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.prizePointsViewScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.pathParameters['lang'];
                  final id = state.pathParameters['id'] ?? '';
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: ChangeNotifierProvider(
                      create: (_) => PointsController(),
                      child: PrizeScreen(true,id),
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                }
            ),
            GoRoute(
                path: 'categories-prize-point-screen',
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoutes.CategoriesprizePointsViewScreen.name,
                pageBuilder: (context, state) {
                  final lang = state.pathParameters['lang'];
                  if (lang != null) {
                    final locale = Locale(lang);
                    context.setLocale(locale);
                  }
                  final animationController = AnimationController(
                    vsync: ticker,
                  );
                  animationController.addStatusListener((status) {
                    if (status == AnimationStatus.completed ||
                        status == AnimationStatus.dismissed) {
                      animationController.dispose();
                    }
                  });
                  return AppRouterTransitions.slideTransition(
                    key: state.pageKey,
                    child: ChangeNotifierProvider(
                      create: (_) => PointsController(),
                      child: const PointsCategoriesScreen(true,),
                    ),
                    animation: animationController,
                    begin: const Offset(1.0, 0.0),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'fawryProviderScreen',
                    parentNavigatorKey: rootNavigatorKey,
                    name: AppRoutes.fawryProviderScreen.name,
                    pageBuilder: (context, state) {
                      //  Offset? begin = state.extra is Offset ? state.extra as Offset : null;
                      final lang = state.pathParameters['lang'];
                      if (lang != null) {
                        final locale = Locale(lang);
                        context.setLocale(locale);
                      }
                      final animationController = AnimationController(
                        vsync: ticker,
                      );
                      // Make sure to dispose the controller after the transition is complete
                      animationController.addStatusListener((status) {
                        if (status == AnimationStatus.completed ||
                            status == AnimationStatus.dismissed) {
                          animationController.dispose();
                        }
                      });
                      return AppRouterTransitions.slideTransition(
                        key: state.pageKey,
                        child: FawryProviderScreen(),
                        animation: animationController,
                        begin: const Offset(1.0, 0.0),
                      );
                    },
                  ),
                ]
            ),
          ]
      ),

    ],
    debugLogDiagnostics: true,
    errorBuilder: (context, state) {
      // Track error screen for Sentry
      final screenName = state.uri.path.split('/').last;
      TelegramErrorService.setCurrentScreen(screenName);

      // على الويب، عند حدوث خطأ 404، إعادة توجيه إلى splash screen
      if (kIsWeb || PlatformIs.web) {
        try {
          final lang = state.pathParameters['lang'] ??
              ((state.uri.pathSegments.isNotEmpty &&
                  (state.uri.pathSegments.first == 'ar' || state.uri.pathSegments.first == 'en'))
                  ? state.uri.pathSegments.first
                  : context.locale.languageCode);
          // إعادة التوجيه إلى splash screen
          Future.microtask(() {
            if (context.mounted) {
              try {
                context.go('/$lang/splash-screen');
              } catch (e) {
                debugPrint('Error redirecting to splash: $e');
              }
            }
          });
          return const SplashScreen();
        } catch (e) {
          debugPrint('Error in errorBuilder: $e');
          return const SplashScreen();
        }
      }
      return const NotFoundScreen();
    },
  );
}
