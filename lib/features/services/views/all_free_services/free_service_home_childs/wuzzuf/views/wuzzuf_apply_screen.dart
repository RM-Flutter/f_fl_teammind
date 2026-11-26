import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/routing/app_router.dart';
import 'package:app_test/core/services/alert_service/alerts_service.dart';
import 'package:app_test/core/widgets/app_bar_with_bookmark.widget.dart';
import 'package:app_test/core/widgets/app_card.widget.dart';
import 'package:app_test/core/widgets/app_section_header.widget.dart';
import 'package:app_test/core/widgets/custom_elevated_button.widget.dart';
import 'package:app_test/core/widgets/searchable_dropdown_sheet.dart';
import 'package:app_test/core/widgets/text_form_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../controllers/wuzzuf_apply_controller.dart';
import '../data/models/wuzzuf_job_model.dart';
import '../data/repos/wuzzuf_repo.dart';
import 'widgets/wuzzuf_common_widget.dart';

/// Apply form. Pops `true` when the application was sent, `false` when the server refused
/// it for a reason that closes the form (already applied, job closed, deadline passed).
class WuzzufApplyScreen extends StatefulWidget {
  final WuzzufJobModel job;

  const WuzzufApplyScreen({super.key, required this.job});

  @override
  State<WuzzufApplyScreen> createState() => _WuzzufApplyScreenState();
}

class _WuzzufApplyScreenState extends State<WuzzufApplyScreen> {
  late final WuzzufApplyController _controller = WuzzufApplyController(job: widget.job);
  final _formKey = GlobalKey<FormState>();
  bool _showCvError = false;

  /// After the first submit, fields re-check as the user types, so a fixed field loses its error.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  final GlobalKey _cvKey = GlobalKey();
  bool _moreOpen = false;
  final TextEditingController _availableFromText = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.init(context));
  }

  @override
  void dispose() {
    _controller.dispose();
    _availableFromText.dispose();
    super.dispose();
  }

  Future<void> _pickCv() async {
    final error = await _controller.pickCv();
    if (!mounted) return;
    if (error != null) {
      final message = switch (error) {
        WuzzufCvError.wrongType => AppStrings.wuzzufCvWrongType.tr(),
        WuzzufCvError.tooLarge => AppStrings.wuzzufCvTooLarge.tr(),
        WuzzufCvError.unreadable => AppStrings.wuzzufCvUnreadable.tr(),
      };
      AlertsService.error(context: context, title: AppStrings.error.tr(), message: message);
      return;
    }
    if (_controller.cvBytes != null) setState(() => _showCvError = false);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    final cvOk = _controller.cvBytes != null;
    setState(() {
      _showCvError = !cvOk;
      _autovalidate = AutovalidateMode.onUserInteraction;
      // An invalid optional field may be hidden inside "More info".
      if (!formOk && !_moreOpen && _hasInvalidOptionalField()) _moreOpen = true;
    });
    if (!formOk || !cvOk) {
      _scrollToFirstError(cvMissing: !cvOk);
      return;
    }

    final result = await _controller.submit(context);
    if (!mounted) return;
    if (result.isSuccess) {
      context.pop(true);
      return;
    }
    final message = WuzzufUi.failureMessage(result.failure);
    switch (result.failure) {
      case WuzzufFailure.alreadyApplied:
        AlertsService.warning(context: context, title: AppStrings.wuzzufAlreadyApplied.tr(), message: message);
        context.pop(false);
      case WuzzufFailure.notFound:
      case WuzzufFailure.deadlinePassed:
        AlertsService.error(context: context, title: AppStrings.error.tr(), message: message);
        context.pop(false);
      case WuzzufFailure.unauthorized:
        AlertsService.error(context: context, title: AppStrings.wuzzufLoginRequiredTitle.tr(), message: message);
      default:
        AlertsService.error(context: context, title: AppStrings.error.tr(), message: message);
    }
  }

  /// Brings the first problem into view: the CV card, or the first field showing an error.
  void _scrollToFirstError({required bool cvMissing}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      BuildContext? target = cvMissing ? _cvKey.currentContext : null;
      if (target == null) {
        void visit(Element e) {
          if (target != null) return;
          if (e.widget is FormField && (e as StatefulElement).state is FormFieldState) {
            final state = e.state as FormFieldState;
            if (state.hasError) {
              target = e;
              return;
            }
          }
          e.visitChildren(visit);
        }

        (_formKey.currentContext as Element?)?.visitChildren(visit);
      }
      if (target != null) {
        Scrollable.ensureVisible(target!, duration: AppMotion.normal, alignment: 0.2);
      }
    });
  }

  bool _hasInvalidOptionalField() {
    final c = _controller;
    return _maxLen(c.currentJobTitle.text, 255) != null ||
        _yearsValidator(c.yearsOfExperience.text) != null ||
        _maxLen(c.university.text, 255) != null ||
        _salaryValidator(c.expectedSalary.text) != null ||
        _linkedinValidator(c.linkedinUrl.text) != null ||
        _maxLen(c.coverLetter.text, 10000) != null;
  }

  // ---- Validators (same limits as the server) ----

  String? _required(String? v, {int max = 255}) {
    if (v == null || v.trim().isEmpty) return AppStrings.wuzzufRequired.tr();
    return _maxLen(v, max);
  }

  String? _maxLen(String? v, int max) =>
      (v ?? '').trim().length > max ? AppStrings.wuzzufMaxChars.tr(args: ['$max']) : null;

  String? _emailValidator(String? v) {
    final r = _required(v);
    if (r != null) return r;
    return WuzzufApplyController.isValidEmail(v!) ? null : AppStrings.wuzzufInvalidEmail.tr();
  }

  String? _yearsValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = int.tryParse(v.trim());
    return n == null || n < 0 || n > 60 ? AppStrings.wuzzufInvalidYears.tr() : null;
  }

  String? _salaryValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = int.tryParse(v.trim());
    return n == null || n < 0 ? AppStrings.wuzzufInvalidNumber.tr() : null;
  }

  String? _linkedinValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final m = _maxLen(v, 255);
    if (m != null) return m;
    return WuzzufApplyController.isValidUrl(v) ? null : AppStrings.wuzzufInvalidUrl.tr();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        backgroundColor: Color(AppColors.background),
        appBar: AppBarWithBookmark(
          backgroundColor: Color(AppColors.background),
          leading: const AppBackButton(),
          title: AppStrings.wuzzufApplyTitle.tr(),
          routeName: AppRoutes.wuzzufApplyScreen.name,
        ),
        body: Consumer<WuzzufApplyController>(
          builder: (context, c, _) => Form(
            key: _formKey,
            autovalidateMode: _autovalidate,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.listBottom),
              children: [
                _buildJobSummary(),
                const SizedBox(height: AppSpacing.section),
                AppSectionHeader(title: AppStrings.wuzzufCv.tr()),
                const SizedBox(height: AppSpacing.sectionHeaderGap),
                _buildCvPicker(c),
                const SizedBox(height: AppSpacing.section),
                AppSectionHeader(title: AppStrings.wuzzufBasicInfo.tr()),
                const SizedBox(height: AppSpacing.sectionHeaderGap),
                AppCard(
                  child: Column(
                    children: [
                      _field(AppStrings.wuzzufFullName.tr(), c.fullName, validator: (v) => _required(v), required: true),
                      _field(AppStrings.email.tr(), c.email,
                          validator: _emailValidator, keyboard: TextInputType.emailAddress, required: true),
                      _field(AppStrings.phoneNumber.tr(), c.phone,
                          validator: (v) => _required(v, max: 50), keyboard: TextInputType.phone, required: true, last: true),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.section),
                _buildMoreInfo(c),
                const SizedBox(height: AppSpacing.section),
                CustomElevatedButton(
                  title: AppStrings.wuzzufSubmitApplication.tr(),
                  icon: Icons.send_rounded,
                  isFuture: true,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJobSummary() {
    final job = widget.job;
    return AppCard(
      child: Row(
        children: [
          WuzzufCompanyBadge(name: job.companyName),
          gapW12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(AppColors.secondaryButton))),
                if (job.companyName != null)
                  Text(job.companyName!, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCvPicker(WuzzufApplyController c) {
    final color = Color(AppColors.buttons);
    final hasFile = c.cvBytes != null;
    final errorColor = Color(AppColors.failureRed);
    return Column(
      key: _cvKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          onTap: hasFile ? null : _pickCv,
          border: _showCvError ? Border.all(color: errorColor) : null,
          child: hasFile
              ? Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Icon(Icons.description_outlined, color: color),
                    ),
                    gapW12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.cvFileName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                          gapH2,
                          Text(_formatSize(c.cvSize ?? 0), style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    TextButton(onPressed: _pickCv, child: Text(AppStrings.wuzzufChangeFile.tr())),
                    IconButton(
                      tooltip: AppStrings.wuzzufRemoveFile.tr(),
                      onPressed: c.removeCv,
                      icon: Icon(Icons.close_rounded, color: Colors.grey.shade600),
                    ),
                  ],
                )
              : Column(
                  children: [
                    gapH4,
                    Icon(Icons.cloud_upload_outlined, size: 36, color: color),
                    gapH8,
                    Text(AppStrings.wuzzufUploadCv.tr(),
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
                    gapH4,
                    Text(AppStrings.wuzzufCvHint.tr(), style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                    gapH4,
                  ],
                ),
        ),
        if (_showCvError)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSizes.s12, top: AppSizes.s6),
            child: Text(AppStrings.wuzzufCvRequired.tr(), style: TextStyle(color: errorColor, fontSize: 12)),
          ),
        if (!hasFile)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.pushNamed(
                AppRoutes.cvGeneratorScreen.name,
                pathParameters: {'lang': context.locale.languageCode},
              ),
              icon: const Icon(Icons.auto_fix_high, size: 18),
              label: Text(AppStrings.wuzzufNoCvTip.tr()),
            ),
          ),
      ],
    );
  }

  Widget _buildMoreInfo(WuzzufApplyController c) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: () => setState(() => _moreOpen = !_moreOpen),
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  Icon(Icons.person_search_outlined, color: Color(AppColors.buttons)),
                  gapW8,
                  Expanded(
                    child: Text(AppStrings.wuzzufMoreInfo.tr(),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                  AnimatedRotation(
                    turns: _moreOpen ? 0.5 : 0,
                    duration: AppMotion.normal,
                    child: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: AppMotion.normal,
            crossFadeState: _moreOpen ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: AppSpacing.cardPadding.copyWith(top: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _label(AppStrings.gender.tr()),
                  Wrap(
                    spacing: AppSizes.s8,
                    children: ['male', 'female'].map((g) {
                      final selected = c.gender == g;
                      return ChoiceChip(
                        label: Text(WuzzufUi.genderLabel(g)),
                        selected: selected,
                        onSelected: (_) => c.setGender(selected ? null : g),
                      );
                    }).toList(),
                  ),
                  gapH12,
                  _dropdown(AppStrings.nationality.tr(), c.nationality, c.nationalities, c.setNationality),
                  _dropdown(AppStrings.country.tr(), c.country, c.countries, (v) => c.setCountry(context, v)),
                  if (c.states.isNotEmpty) _dropdown(AppStrings.wuzzufState.tr(), c.state, c.states, c.setState),
                  _field(AppStrings.currentJobTitle.tr(), c.currentJobTitle, validator: (v) => _maxLen(v, 255)),
                  _field(AppStrings.wuzzufYearsOfExperience.tr(), c.yearsOfExperience,
                      validator: _yearsValidator,
                      keyboard: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)]),
                  _lookup(AppStrings.wuzzufJobLevel.tr(), c.jobLevel, c.lookups.jobLevels, c.setJobLevel),
                  _lookup(AppStrings.wuzzufSpecialty.tr(), c.specialty, c.lookups.specialties, c.setSpecialty),
                  _lookup(AppStrings.wuzzufEducationLevel.tr(), c.educationLevel, c.lookups.educationLevels,
                      c.setEducationLevel),
                  _field(AppStrings.wuzzufUniversity.tr(), c.university, validator: (v) => _maxLen(v, 255)),
                  _field(AppStrings.wuzzufExpectedSalary.tr(), c.expectedSalary,
                      validator: _salaryValidator,
                      keyboard: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly]),
                  _datePicker(c),
                  _field(AppStrings.wuzzufLinkedin.tr(), c.linkedinUrl,
                      validator: _linkedinValidator, keyboard: TextInputType.url, hint: 'https://linkedin.com/in/...'),
                  _field(AppStrings.wuzzufCoverLetter.tr(), c.coverLetter,
                      validator: (v) => _maxLen(v, 10000),
                      maxLines: 6,
                      hint: AppStrings.wuzzufCoverLetterHint.tr(),
                      last: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.s6),
        child: Text.rich(
          TextSpan(
            text: text,
            children: [
              if (required) TextSpan(text: ' *', style: TextStyle(color: Color(AppColors.failureRed))),
            ],
          ),
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
        ),
      );

  Widget _field(
    String label,
    TextEditingController controller, {
    String? Function(String?)? validator,
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
    String? hint,
    bool required = false,
    bool last = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : AppSizes.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label(label, required: required),
          TextFormWidget(
            textEditingController: controller,
            validatorFunc: validator,
            textInputType: maxLines > 1 ? TextInputType.multiline : keyboard,
            inputFormatters: formatters,
            minLines: maxLines > 1 ? 4 : 1,
            maxLines: maxLines,
            hint: hint ?? label,
            textStyle: AppField.valueStyle,
          ),
        ],
      ),
    );
  }

  Widget _dropdown(
    String label,
    Map<String, dynamic>? value,
    List<Map<String, dynamic>> items,
    void Function(Map<String, dynamic>?) onChanged,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label(label),
          SearchableDropdownSheet(
            selectedValue: value,
            items: items,
            nameKey: 'title',
            hintText: AppStrings.wuzzufSelect.tr(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _lookup(
    String label,
    WuzzufLookupItem? value,
    List<WuzzufLookupItem> items,
    void Function(WuzzufLookupItem?) onChanged,
  ) {
    return _dropdown(
      label,
      value?.toDropdownMap(),
      items.map((e) => e.toDropdownMap()).toList(),
      (map) => onChanged(map == null ? null : items.where((e) => e.id == map['id']).firstOrNull),
    );
  }

  Widget _datePicker(WuzzufApplyController c) {
    final value = c.availableFrom;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label(AppStrings.wuzzufAvailableFrom.tr()),
          TextFormWidget(
            readOnly: true,
            textStyle: AppField.valueStyle,
            hint: AppStrings.wuzzufSelect.tr(),
            textEditingController: _availableFromText
              ..text = value == null ? '' : WuzzufUi.formatDate(context, value),
            suffix: value == null
                ? const Icon(Icons.calendar_month_outlined)
                : IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => c.setAvailableFrom(null)),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: value ?? now,
                firstDate: DateTime(now.year, now.month, now.day),
                lastDate: DateTime(now.year + 3),
              );
              if (picked != null) c.setAvailableFrom(picked);
            },
          ),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / 1024).ceil().clamp(1, 1024)} KB';
  }
}
