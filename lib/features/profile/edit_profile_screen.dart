import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/validators.dart';
import 'package:catalyst/core/widgets/labeled_field.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _programController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _portfolioController = TextEditingController();
  final TextEditingController _skillController = TextEditingController();
  final List<String> _skills = <String>[];
  bool _initialized = false;

  @override
  void dispose() {
    _programController.dispose();
    _yearController.dispose();
    _bioController.dispose();
    _portfolioController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  void _hydrate(StudentProfile profile) {
    if (_initialized) {
      return;
    }
    _initialized = true;
    _programController.text = profile.program;
    _yearController.text =
        profile.graduationYear == 0 ? '' : profile.graduationYear.toString();
    _bioController.text = profile.bio;
    _portfolioController.text = profile.portfolioUrl;
    _skills.addAll(profile.skills);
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

  Future<void> _save(StudentProfile base) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final StudentProfile updated = base.copyWith(
      program: _programController.text.trim(),
      graduationYear: int.tryParse(_yearController.text.trim()) ?? 0,
      bio: _bioController.text.trim(),
      portfolioUrl: _portfolioController.text.trim(),
      skills: List<String>.from(_skills),
    );
    final bool ok = await ref
        .read(profileControllerProvider.notifier)
        .save(updated);
    if (!mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Profile updated.')));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = ref.watch(currentUserProvider)?.id;
    final StudentProfile? profile = ref.watch(myProfileProvider).value;
    final bool isLoading = ref.watch(profileControllerProvider).isLoading;

    if (profile == null || userId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }
    _hydrate(profile);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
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
                      label: 'Program',
                      controller: _programController,
                      hint: 'e.g. BSc Software Engineering',
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Graduation year',
                      controller: _yearController,
                      hint: 'e.g. 2026',
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Bio',
                      controller: _bioController,
                      hint: 'Tell startups who you are...',
                      maxLines: 4,
                      maxLength: 300,
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Portfolio URL',
                      controller: _portfolioController,
                      hint: 'https://...',
                      keyboardType: TextInputType.url,
                      validator: Validators.url,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Skills',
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
                              hintText: 'Add a skill and press +',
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
                              deleteIcon: const Icon(Icons.close_rounded, size: 16),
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
              onPressed: isLoading ? null : () => _save(profile),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Save profile'),
            ),
          ),
        ],
      ),
    );
  }
}
