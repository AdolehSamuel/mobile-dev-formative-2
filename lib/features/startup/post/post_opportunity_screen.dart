import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/formatters.dart';
import 'package:catalyst/core/utils/validators.dart';
import 'package:catalyst/core/widgets/labeled_field.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class PostOpportunityScreen extends ConsumerStatefulWidget {
  const PostOpportunityScreen({this.opportunityId, super.key});

  final String? opportunityId;

  bool get isEditing => opportunityId != null;

  @override
  ConsumerState<PostOpportunityScreen> createState() =>
      _PostOpportunityScreenState();
}

class _PostOpportunityScreenState
    extends ConsumerState<PostOpportunityScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _stipendController = TextEditingController();
  final TextEditingController _positionsController = TextEditingController(
    text: '1',
  );
  final TextEditingController _skillController = TextEditingController();
  final List<String> _skills = <String>[];

  RoleCategory _category = RoleCategory.software;
  WorkMode _workMode = WorkMode.remote;
  CommitmentType _commitment = CommitmentType.partTime;
  bool _isPaid = true;
  DateTime _deadline = DateTime.now().add(const Duration(days: 14));
  bool _initialized = false;
  static const Uuid _uuid = Uuid();

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _stipendController.dispose();
    _positionsController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  void _hydrate(Opportunity opportunity) {
    if (_initialized) {
      return;
    }
    _initialized = true;
    _titleController.text = opportunity.title;
    _summaryController.text = opportunity.summary;
    _descriptionController.text = opportunity.description;
    _locationController.text = opportunity.location;
    _stipendController.text = opportunity.stipend;
    _positionsController.text = opportunity.positions.toString();
    _skills.addAll(opportunity.requiredSkills);
    _category = opportunity.category;
    _workMode = opportunity.workMode;
    _commitment = opportunity.commitment;
    _isPaid = opportunity.isPaid;
    _deadline = opportunity.deadline;
  }

  void _addSkill() {
    final String value = _skillController.text.trim();
    if (value.isEmpty || _skills.contains(value)) {
      return;
    }
    setState(() {
      _skills.add(value);
      _skillController.clear();
    });
  }

  Future<void> _pickDeadline() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  Future<void> _submit(Startup startup, Opportunity? existing) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Add at least one required skill.')),
        );
      return;
    }
    FocusScope.of(context).unfocus();
    final Opportunity opportunity = Opportunity(
      id: existing?.id ?? _uuid.v4(),
      startupId: startup.id,
      startupName: startup.name,
      title: _titleController.text.trim(),
      summary: _summaryController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      requiredSkills: List<String>.from(_skills),
      workMode: _workMode,
      commitment: _commitment,
      location: _locationController.text.trim(),
      isPaid: _isPaid,
      stipend: _stipendController.text.trim().isEmpty
          ? (_isPaid ? 'Paid' : 'Unpaid')
          : _stipendController.text.trim(),
      positions: int.tryParse(_positionsController.text.trim()) ?? 1,
      status: existing?.status ?? OpportunityStatus.open,
      deadline: _deadline,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final bool ok = widget.isEditing
        ? await ref
              .read(opportunityControllerProvider.notifier)
              .saveOpportunity(opportunity)
        : await ref
              .read(opportunityControllerProvider.notifier)
              .create(opportunity);
    if (!mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing ? 'Opportunity updated.' : 'Opportunity posted.',
            ),
          ),
        );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Startup? startup = ref.watch(myStartupProvider).value;
    final bool isLoading =
        ref.watch(opportunityControllerProvider).isLoading;
    final Opportunity? existing = widget.opportunityId == null
        ? null
        : ref.watch(opportunityByIdProvider(widget.opportunityId!)).value;

    if (startup == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }
    if (existing != null) {
      _hydrate(existing);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit opportunity' : 'New opportunity'),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LabeledField(
                      label: 'Role title',
                      controller: _titleController,
                      hint: 'e.g. Flutter Engineering Intern',
                      validator: (String? v) =>
                          Validators.required(v, field: 'Title'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Short summary',
                      controller: _summaryController,
                      hint: 'One line shown on the card',
                      maxLength: 90,
                      validator: (String? v) =>
                          Validators.required(v, field: 'Summary'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Description',
                      controller: _descriptionController,
                      hint: 'What will the intern actually do?',
                      maxLines: 6,
                      maxLength: 800,
                      validator: (String? v) =>
                          Validators.required(v, field: 'Description'),
                    ),
                    const SizedBox(height: 16),
                    _EnumDropdown<RoleCategory>(
                      label: 'Category',
                      value: _category,
                      values: RoleCategory.values,
                      labelBuilder: (RoleCategory c) => c.label,
                      onChanged: (RoleCategory v) =>
                          setState(() => _category = v),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _EnumDropdown<WorkMode>(
                            label: 'Work mode',
                            value: _workMode,
                            values: WorkMode.values,
                            labelBuilder: (WorkMode v) => v.label,
                            onChanged: (WorkMode v) =>
                                setState(() => _workMode = v),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _EnumDropdown<CommitmentType>(
                            label: 'Commitment',
                            value: _commitment,
                            values: CommitmentType.values,
                            labelBuilder: (CommitmentType v) => v.label,
                            onChanged: (CommitmentType v) =>
                                setState(() => _commitment = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Location',
                      controller: _locationController,
                      hint: 'e.g. Kigali or Remote',
                      validator: (String? v) =>
                          Validators.required(v, field: 'Location'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: LabeledField(
                            label: 'Positions',
                            controller: _positionsController,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(2),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const SizedBox(height: 2),
                              const Text(
                                'Paid role',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              Switch.adaptive(
                                value: _isPaid,
                                activeThumbColor: AppColors.primary,
                                onChanged: (bool v) =>
                                    setState(() => _isPaid = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Compensation detail',
                      controller: _stipendController,
                      hint: _isPaid ? 'e.g. 150 USD / month' : 'e.g. Certificate',
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Application deadline',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickDeadline,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.event_outlined,
                              size: 20,
                              color: AppColors.inkFaint,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              Formatters.fullDate(_deadline),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.inkFaint,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Required skills',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _skillController,
                            onSubmitted: (String _) => _addSkill(),
                            decoration: const InputDecoration(
                              hintText: 'e.g. Flutter',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 52,
                          width: 52,
                          child: ElevatedButton(
                            onPressed: _addSkill,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(52, 52),
                            ),
                            child: const Icon(Icons.add_rounded),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _skills
                          .map(
                            (String skill) => Chip(
                              label: Text(skill),
                              onDeleted: () =>
                                  setState(() => _skills.remove(skill)),
                              deleteIcon:
                                  const Icon(Icons.close_rounded, size: 16),
                              backgroundColor: AppColors.primarySoft,
                              labelStyle: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              14 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _submit(startup, existing),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      widget.isEditing
                          ? 'Save changes'
                          : 'Publish opportunity',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnumDropdown<T> extends StatelessWidget {
  const _EnumDropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.labelBuilder,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> values;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          items: values
              .map(
                (T item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(labelBuilder(item)),
                ),
              )
              .toList(),
          onChanged: (T? selected) {
            if (selected != null) {
              onChanged(selected);
            }
          },
        ),
      ],
    );
  }
}
