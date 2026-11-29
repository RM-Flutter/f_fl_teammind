import 'package:app_test/core/utils/app_styles.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/services/layout_service.dart';
import 'dart:convert';

import 'package:app_test/features/home/controllers/home_controller.dart';
import 'package:app_test/features/personal_profile/controllers/personal_profile_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/constants/user_consts.dart';
import 'package:app_test/core/models/settings/user_settings.model.dart';
import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/services/app_config_service.dart';
import 'package:app_test/core/services/backend_services/api_service/dio_api_service/shared.dart';
import 'package:app_test/core/services/localization_service.dart';
import 'package:app_test/core/utils/custom_shimmer_loading/shimmer_animated_loading.dart';
import 'package:app_test/features/more/customized_notification/views/customize_notification_screen.dart';
import 'package:app_test/core/constants/app_design.dart';

class FreeServiceMoreScreen extends StatefulWidget {
  const FreeServiceMoreScreen({super.key});

  @override
  State<FreeServiceMoreScreen> createState() => _FreeServiceMoreScreenState();
}

class _FreeServiceMoreScreenState extends State<FreeServiceMoreScreen> {
  final ValueNotifier<bool?> isLogout = ValueNotifier<bool?>(null);

  @override
  void initState() {
    super.initState();
    isLogout.addListener(() {
      if (isLogout.value == false) {
        context.pop();
      } else if (isLogout.value == true) {
        context.pop();

        PersonalProfileController().logout(context: context);
      }
    });
  }

  @override
  void dispose() {
    isLogout.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    var jsonString;
    var gCache;
    jsonString = CacheHelper.getString("US1");
    if (jsonString != null && jsonString.isNotEmpty && jsonString != "") {
      gCache = json.decode(jsonString) as Map<String, dynamic>; // Convert String back to JSON
      UserSettingConst.userSettings = UserSettingsModel.fromJson(gCache);
    }

    return Consumer<HomeController>(
      builder: (context, value, child) {
        // Same layout as the More tab: fixed header height, avatar on the card's edge.
        final safeTop = MediaQuery.paddingOf(context).top;
        final cardTop = safeTop + AppSizes.moreHeaderBelowSafeArea;
        const avatar = AppSizes.moreAvatar;
        final name = (gCache?['name'] ?? '').toString();
        final job = (gCache?['job_title'] ?? '').toString();
        return Scaffold(
          body: Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(
                  alignment: Alignment.topCenter,
                  color: Color(AppColors.secondaryButton),
                  child: SizedBox(
                    height: cardTop + AppRadius.xl,
                    width: double.infinity,
                    child: Image.asset(
                      "assets/images/png/more_back.png",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned.fill(
                  top: cardTop,
                  child: Container(
                    decoration: ShapeDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(0, 0),
                        end: const Alignment(1, 0),
                        colors: [Color(AppColors.background), Color(AppColors.cardBackground)],
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(AppRadius.xl),
                          topRight: Radius.circular(AppRadius.xl),
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Room for the lower half of the avatar, then name and job title.
                        const SizedBox(height: avatar / 2 + AppSpacing.md),
                        if (name.isNotEmpty)
                          Padding(
                            padding: AppSpacing.pagePadding,
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppStyles.heading(context)
                                  .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ),
                        if (job.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Padding(
                            padding: AppSpacing.pagePadding,
                            child: Text(
                              job,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppStyles.greyContent(context)
                                  .copyWith(fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: ListView(
                              // A ListView adds the status-bar height on top by itself.
                              padding: const EdgeInsets.only(bottom: AppSpacing.md),
                              children: [
                                Center(
                                  child: ConstrainedBox(
                                    constraints: LayoutService.contentConstraints(context),
                                    child: Container(
                                      padding: const EdgeInsetsDirectional.only(start: 16),
                                      alignment: LocalizationService.isArabic(context: context)? Alignment.centerRight:Alignment.centerLeft,
                                      child: Text(AppStrings.functionality.tr().toUpperCase(),
                                          style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(AppColors.buttons))),
                                    ),
                                  ),
                                ),

                                const SizedBox(height : 15),
                                DefaultListTile(
                                  title: AppStrings.home.tr(),
                                  src: "assets/images/svg/free_home.svg",
                                  onTap: () {
                                    context.goNamed(
                                      AppRoutes.freeServicesHome.name,
                                      pathParameters: {'lang': context.locale.languageCode,},
                                    );
                                  },
                                ),
                                DefaultListTile(
                                  title: AppStrings.articlesNew.tr(),
                                  src: "assets/images/svg/man.svg",
                                  onTap: () {
                                    if (kIsWeb) {
                                      context.pushNamed(
                                        AppRoutes.defaultListPage.name,
                                        pathParameters: {
                                          "lang": context.locale.languageCode,
                                          "type": "blogs"
                                        },
                                      );
                                    } else {
                                      context.pushNamed(
                                        AppRoutes.defaultPage.name,
                                        pathParameters: {
                                          "lang": context.locale.languageCode,
                                          "type": "blogs"
                                        },
                                      );
                                    }
                                  },
                                ),
                                DefaultListTile(
                                  title: AppStrings.aboutComapny.tr(),
                                  src: "assets/images/svg/map.svg",
                                  onTap: () {
                                    context.pushNamed(
                                      AppRoutes.aboutUsScreen.name,
                                      pathParameters: {
                                        "lang": context.locale.languageCode,
                                      },
                                    );
                                  },
                                ),
                              const SizedBox(height : 35),
                                Center(
                                  child: ConstrainedBox(
                                    constraints: LayoutService.contentConstraints(context),
                                    child: Container(
                                      padding: const EdgeInsetsDirectional.only(start: 16),
                                      alignment: LocalizationService.isArabic(context: context)? Alignment.centerRight:Alignment.centerLeft,
                                      child: Text(AppStrings.myAccount.tr().toUpperCase(),
                                          style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(AppColors.buttons))),
                                    ),
                                  ),
                                ),
                                const SizedBox(height : 15),
                                DefaultListTile(
                                  title:AppStrings.customizeNotifications.tr(),
                                  src: "assets/images/svg/mcn.svg",
                                  onTap: () {
                                    showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return const CustomizeNotificationScreen();
                                        });
                                  },
                                ),
                                DefaultListTile(
                                  title:AppStrings.languageSettings.tr(),
                                  src: "assets/images/svg/mls.svg",
                                  onTap: () {
                                    context.pushNamed(AppRoutes.langSettingScreen.name,
                                        pathParameters: {'lang': context.locale.languageCode,
                                        });
                                  },
                                ),
                                DefaultListTile(
                                  title:AppStrings.updatePassword.tr(),
                                  src: "assets/images/svg/mup.svg",
                                  onTap: () {
                                    context.pushNamed(
                                      AppRoutes.updatePassword.name,
                                      pathParameters: {
                                        "lang": context.locale.languageCode,
                                      },
                                    );
                                  },
                                ),
                                DefaultListTile(
                                  title: AppStrings.personalInfo.tr(),
                                  src: "assets/images/svg/mpi.svg",
                                  onTap: () {
                                    context.pushNamed(
                                      AppRoutes.personalProfile.name,
                                      pathParameters: {
                                        "lang": context.locale.languageCode,
                                      },
                                    );
                                  },
                                ),
                                DefaultListTile(
                                  title: AppStrings.logout.tr(),
                                  src: "assets/images/svg/mlo.svg",
                                  onTap: () async {
                                    final appConfigService =
                                    Provider.of<AppConfigService>(context,
                                        listen: false);
                                    appConfigService.logout(context, viewAlert: true).then((v) {
                                      context.goNamed(
                                        AppRoutes.splash.name,
                                        pathParameters: {'lang': context.locale.languageCode,},
                                      );
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: cardTop - avatar / 2,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: GestureDetector(
                        onTap:(){
                          context.pushNamed(AppRoutes.personalProfile.name,
                              pathParameters: {'lang': context.locale.languageCode,
                              });
                        },
                        child: CachedNetworkImage(
                            imageUrl:(gCache != null)? gCache['photo'] : "https://th.bing.com/th/id/OIP.NV-x3Km5_nHK2ZcRuqV5OgHaHa?rs=1&pid=ImgDetMain",
                            fit: BoxFit.cover,
                            height: avatar,
                            width: avatar,
                            placeholder: (context, url) => const ShimmerAnimatedLoading(
                              width: avatar,
                              height: avatar,
                              circularRaduis: avatar,
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.image_not_supported_outlined,
                            )),
                      ),
                    ),
                  ),
                )
              ]
          ),
        );
      },
    );
  }
}

class DefaultListTile extends StatelessWidget {
  final String src;
  final String title;
  final VoidCallback? onTap;

  const DefaultListTile({
    super.key,
    required this.src,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: LayoutService.contentConstraints(context),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 2),
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: SvgPicture.asset(
                  src,
                  color: Color(AppColors.buttons),
                  fit: BoxFit.scaleDown,
                  width: 20, height: 20,
                ),
                title: Text(
                  title.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                onTap: onTap ?? () {},
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: Color(AppColors.divider).withValues(alpha: 0.5),
              indent: 20,
              endIndent: 20,
            ),
          ],
        ),
      ),
    );
  }
}
