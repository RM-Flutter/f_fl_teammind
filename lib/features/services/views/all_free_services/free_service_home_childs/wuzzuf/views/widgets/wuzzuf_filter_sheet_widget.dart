import 'package:app_test/core/constants/app_sizes.dart';
import 'package:app_test/core/constants/app_strings.dart';
import 'package:app_test/core/widgets/app_filter_actions.widget.dart';
import 'package:app_test/core/widgets/searchable_dropdown_sheet.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../controllers/wuzzuf_jobs_controller.dart';
import '../../data/models/wuzzuf_job_model.dart';
import 'wuzzuf_common_widget.dart';

/// Bottom sheet with every filter of the jobs list. Opened by [show]; returns the new filter
/// through [onApply].
class WuzzufFilterSheet extends StatefulWidget {
  final WuzzufJobsController controller;
  final void Function(WuzzufJobsFilter filter) onApply;

  const WuzzufFilterSheet({super.key, required this.controller, required this.onApply});

  static Future<void> show(
    BuildContext context, {
    required WuzzufJobsController controller,
    required void Function(WuzzufJobsFilter filter) onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
        child: WuzzufFilterSheet(controller: controller, onApply: onApply),
      ),
    );
  }

  @override
  State<WuzzufFilterSheet> createState() => _WuzzufFilterSheetState();
}

class _WuzzufFilterSheetState extends State<WuzzufFilterSheet> {
  late WuzzufLookupItem? _jobType = widget.controller.filter.jobType;
  late WuzzufLookupItem? _jobLevel = widget.controller.filter.jobLevel;
  late WuzzufLookupItem? _specialty = widget.controller.filter.specialty;
  late WuzzufLookupItem? _education = widget.controller.filter.educationLevel;
  late String? _workPlace = widget.controller.filter.workPlace;
  late Map<String, dynamic>? _country = widget.controller.filter.country;
  late Map<String, dynamic>? _state = widget.controller.filter.state;
  List<Map<String, dynamic>> _states = [];

  @override
  void initState() {
    super.initState();
    if (_country != null) _loadStates();
  }

  Future<void> _loadStates() async {
    final id = int.tryParse('${_country?['id']}');
    if (id == null) return;
    final states = await widget.controller.loadStates(context, id);
    if (mounted) setState(() => _states = states);
  }

  @override
  Widget build(BuildContext context) {
    final lookups = widget.controller.lookups;
    return AppFilterSheetFrame(
      title: AppStrings.filter.tr(),
      onClear: () {
        Navigator.pop(context);
        widget.onApply(WuzzufJobsFilter.empty);
      },
      onApply: () {
        Navigator.pop(context);
        widget.onApply(WuzzufJobsFilter(
          jobType: _jobType,
          jobLevel: _jobLevel,
          specialty: _specialty,
          educationLevel: _education,
          workPlace: _workPlace,
          country: _country,
          state: _state,
        ));
      },
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(AppStrings.wuzzufWorkPlace.tr()),
        Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: ['onSite', 'remote', 'hybrid'].map((value) {
            final selected = _workPlace == value;
            return ChoiceChip(
              label: Text(WuzzufUi.workPlaceLabel(value)),
              avatar: Icon(WuzzufUi.workPlaceIcon(value), size: 16),
              selected: selected,
              onSelected: (_) => setState(() => _workPlace = selected ? null : value),
            );
          }).toList(),
        ),
        ]),
        _lookupField(AppStrings.wuzzufJobType.tr(), lookups.jobTypes, _jobType, (v) => setState(() => _jobType = v)),
        _lookupField(AppStrings.wuzzufJobLevel.tr(), lookups.jobLevels, _jobLevel, (v) => setState(() => _jobLevel = v)),
        _lookupField(AppStrings.wuzzufSpecialty.tr(), lookups.specialties, _specialty, (v) => setState(() => _specialty = v)),
        _lookupField(AppStrings.wuzzufEducationLevel.tr(), lookups.educationLevels, _education,
            (v) => setState(() => _education = v)),
        if (widget.controller.countries.isNotEmpty)
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _label(AppStrings.country.tr()),
          SearchableDropdownSheet(
            selectedValue: _country,
            items: widget.controller.countries,
            nameKey: 'title',
            hintText: AppStrings.wuzzufSelect.tr(),
            onChanged: (value) {
              setState(() {
                _country = value;
                _state = null;
                _states = [];
              });
              _loadStates();
            },
          ),
          ]),
        if (_states.isNotEmpty)
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _label(AppStrings.wuzzufState.tr()),
          SearchableDropdownSheet(
            selectedValue: _state,
            items: _states,
            nameKey: 'title',
            hintText: AppStrings.wuzzufSelect.tr(),
            onChanged: (value) => setState(() => _state = value),
          ),
          ]),
      ],
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.s6),
        child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      );

  Widget _lookupField(
    String title,
    List<WuzzufLookupItem> items,
    WuzzufLookupItem? value,
    void Function(WuzzufLookupItem?) onChanged,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(title),
        SearchableDropdownSheet(
          selectedValue: value?.toDropdownMap(),
          items: items.map((e) => e.toDropdownMap()).toList(),
          nameKey: 'title',
          hintText: AppStrings.wuzzufSelect.tr(),
          onChanged: (map) => onChanged(items.firstWhere((e) => e.id == map['id'], orElse: () => items.first)),
        ),
      ],
    );
  }
}
