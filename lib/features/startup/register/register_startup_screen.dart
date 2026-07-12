import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/validators.dart';
import 'package:catalyst/core/widgets/labeled_field.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class RegisterStartupScreen extends ConsumerStatefulWidget {
  const RegisterStartupScreen({super.key});

  @override
  ConsumerState<RegisterStartupScreen> createState() =>
      _RegisterStartupScreenState();
}

class _RegisterStartupScreenState
    extends ConsumerState<RegisterStartupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _taglineController = TextEditingController();
  final TextEditingController _sectorController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _foundedController = TextEditingController();
  final TextEditingController _teamController = TextEditingController();
  static const Uuid _uuid = Uuid();

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    _sectorController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    _websiteController.dispose();
    _foundedController.dispose();
    _teamController.dispose();
    super.dispose();
  }

  Future<void> _submit(String ownerId) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final Startup startup = Startup(
      id: _uuid.v4(),
      ownerId: ownerId,
      name: _nameController.text.trim(),
      tagline: _taglineController.text.trim(),
      description: _descriptionController.text.trim(),
      sector: _sectorController.text.trim(),
      verificationStatus: VerificationStatus.pending,
      aluRegistrationCode: _codeController.text.trim(),
      website: _websiteController.text.trim(),
      foundedYear: int.tryParse(_foundedController.text.trim()) ?? 0,
      teamSize: int.tryParse(_teamController.text.trim()) ?? 1,
      createdAt: DateTime.now(),
    );
    final bool ok = await ref
        .read(startupControllerProvider.notifier)
        .register(startup);
    if (!mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Startup submitted for review.')),
        );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? ownerId = ref.watch(currentUserProvider)?.id;
    final bool isLoading = ref.watch(startupControllerProvider).isLoading;
    final TextTheme text = Theme.of(context).textTheme;

    ref.listen<AsyncValue<void>>(startupControllerProvider, (
      AsyncValue<void>? previous,
      AsyncValue<void> next,
    ) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(next.error.toString())));
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Register your startup')),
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
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.infoSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.info,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'We verify every startup against the ALU venture '
                              'registry before it goes live.',
                              style: text.bodySmall?.copyWith(
                                color: AppColors.info,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    LabeledField(
                      label: 'Startup name',
                      controller: _nameController,
                      validator: (String? v) =>
                          Validators.required(v, field: 'Name'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Tagline',
                      controller: _taglineController,
                      hint: 'One line about what you do',
                      validator: (String? v) =>
                          Validators.required(v, field: 'Tagline'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Sector',
                      controller: _sectorController,
                      hint: 'e.g. Fintech, AgriTech',
                      validator: (String? v) =>
                          Validators.required(v, field: 'Sector'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'ALU registration code',
                      controller: _codeController,
                      hint: 'e.g. ALU-VEN-2043',
                      validator: (String? v) =>
                          Validators.required(v, field: 'Registration code'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Description',
                      controller: _descriptionController,
                      hint: 'What are you building and why?',
                      maxLines: 5,
                      maxLength: 400,
                      validator: (String? v) =>
                          Validators.required(v, field: 'Description'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Website',
                      controller: _websiteController,
                      hint: 'https://...',
                      keyboardType: TextInputType.url,
                      validator: Validators.url,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: LabeledField(
                            label: 'Founded year',
                            controller: _foundedController,
                            hint: '2025',
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: LabeledField(
                            label: 'Team size',
                            controller: _teamController,
                            hint: '5',
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                          ),
                        ),
                      ],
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
              onPressed: (isLoading || ownerId == null)
                  ? null
                  : () => _submit(ownerId),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Submit for verification'),
            ),
          ),
        ],
      ),
    );
  }
}
