import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/validators.dart';
import 'package:catalyst/core/widgets/labeled_field.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class EditStartupScreen extends ConsumerStatefulWidget {
  const EditStartupScreen({super.key});

  @override
  ConsumerState<EditStartupScreen> createState() => _EditStartupScreenState();
}

class _EditStartupScreenState extends ConsumerState<EditStartupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _taglineController = TextEditingController();
  final TextEditingController _sectorController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _teamController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _taglineController.dispose();
    _sectorController.dispose();
    _descriptionController.dispose();
    _websiteController.dispose();
    _teamController.dispose();
    super.dispose();
  }

  void _hydrate(Startup startup) {
    if (_initialized) {
      return;
    }
    _initialized = true;
    _taglineController.text = startup.tagline;
    _sectorController.text = startup.sector;
    _descriptionController.text = startup.description;
    _websiteController.text = startup.website;
    _teamController.text = startup.teamSize.toString();
  }

  Future<void> _save(Startup base) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final Startup updated = base.copyWith(
      tagline: _taglineController.text.trim(),
      sector: _sectorController.text.trim(),
      description: _descriptionController.text.trim(),
      website: _websiteController.text.trim(),
      teamSize: int.tryParse(_teamController.text.trim()) ?? base.teamSize,
    );
    final bool ok = await ref
        .read(startupControllerProvider.notifier)
        .saveStartup(updated);
    if (!mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Startup updated.')));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Startup? startup = ref.watch(myStartupProvider).value;
    final bool isLoading = ref.watch(startupControllerProvider).isLoading;

    if (startup == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }
    _hydrate(startup);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit startup')),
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
                      label: 'Tagline',
                      controller: _taglineController,
                      validator: (String? v) =>
                          Validators.required(v, field: 'Tagline'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Sector',
                      controller: _sectorController,
                      validator: (String? v) =>
                          Validators.required(v, field: 'Sector'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Description',
                      controller: _descriptionController,
                      maxLines: 5,
                      maxLength: 400,
                      validator: (String? v) =>
                          Validators.required(v, field: 'Description'),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Website',
                      controller: _websiteController,
                      keyboardType: TextInputType.url,
                      validator: Validators.url,
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Team size',
                      controller: _teamController,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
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
              onPressed: isLoading ? null : () => _save(startup),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Save changes'),
            ),
          ),
        ],
      ),
    );
  }
}
