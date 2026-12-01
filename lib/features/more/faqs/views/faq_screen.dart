import 'package:app_test/core/utils/app_styles.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/widgets/page_data_placeholder.widget.dart';
import 'package:app_test/features/more/faqs/controllers/faq_controller.dart';
import 'package:app_test/features/more/faqs/data/models/get_faq_model.dart';
import 'package:app_test/features/more/faqs/views/widgets/faq_loading_widget.dart';
import 'package:app_test/core/constants/app_design.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  _FaqScreenState createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(create: (context) => FaqModelProvider()..getFaq(context),
    child: Consumer<FaqModelProvider>(
      builder: (context, value, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            surfaceTintColor: Colors.transparent,
            title:  Text(AppStrings.faqs.tr().toUpperCase(), style:  AppStyles.heading(context).copyWith(fontSize: 16,
                fontWeight: FontWeight.w700),),
            leading: Padding(
              padding: EdgeInsets.all(AppSizes.s10),
              child: InkWell(
                onTap: () =>  Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(AppColors.secondaryButton)),
                  child: Icon(
                    Icons.arrow_back_sharp,
                    color: Colors.white,
                    size: AppSizes.s18,
                  ),
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
          ),
          body: (!value.isLoading)?(value.questions.isEmpty ? PageDataPlaceholder(
            errorMessage: value.errorMessage,
            onRetry: () => value.getFaq(context),
          ) : ListView.builder(
            padding: EdgeInsets.all(16.0),
            itemCount: value.questions.length,
            itemBuilder: (context, index) {
              return FaqTile(
                item: value.questions[index],
              );
            },
          )):ListView.builder(
            padding: EdgeInsets.all(16.0),
            itemCount: 3,
            itemBuilder: (context, index) {
              return const FaqLoadingWidget();
            },
          ),
        );
      },
    ),
    );
  }
}

class FaqItem {
  final String question;
  final String answer;
  bool isExpanded;

  FaqItem({
    required this.question,
    required this.answer,
    this.isExpanded = false,
  });
}

class FaqTile extends StatefulWidget {
  final Questions item;

  const FaqTile({super.key, required this.item});

  @override
  _FaqTileState createState() => _FaqTileState();
}

class _FaqTileState extends State<FaqTile> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F8FA), // Light blue background like in the image
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            // Top shadow
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: Offset(0, -1), // Slightly offset upwards
              blurRadius: 4,
              spreadRadius: 0,
            ),
            // Bottom shadow
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: Offset(0, 1), // Slightly offset downwards
              blurRadius: 4,
              spreadRadius: 0,
            ),
          ],
        ),
        // ListTile paints its ink on the nearest Material, which the colored Container would hide.
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            title: Text(
              widget.item.question??"",
              style: AppStyles.darkContent(context).copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            iconColor: Colors.grey,
            collapsedIconColor: Colors.grey,
            childrenPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            expandedAlignment: Alignment.centerLeft,
            collapsedBackgroundColor: Colors.transparent,
            children: [
              Text(
                widget.item.answer ?? "",
                style: AppStyles.greyContent(context).copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
