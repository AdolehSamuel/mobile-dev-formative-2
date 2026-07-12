import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/validators.dart';
import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/labeled_field.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/providers/application_providers.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class ApplyScreen extends ConsumerStatefulWidget {
  const ApplyScreen({required this.opportunityId, super.key});

  final String opportunityId;

  @override
  ConsumerState<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends ConsumerState<ApplyScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _coverController = TextEditingController();
  static const Uuid _uuid = Uuid();

  @override
  void dispose() {
    _coverController.dispose();
    super.dispose();
  }

  Future<void> _submit(Opportunity opportunity, AppUser user) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final Application application = Application(
      id: _uuid.v4(),
      opportunityId: opportunity.id,
      opportunityTitle: opportunity.title,
      startupId: opportunity.startupId,
      startupName: opportunity.startupName,
      studentId: user.id,
      studentName: user.name,
      studentHeadline: user.headline ?? '',
      coverNote: _coverController.text.trim(),
      status: ApplicationStatus.submitted,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final bool ok = await ref
        .read(applicationControllerProvider.notifier)
        .submit(application);
    if (!mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Application submitted.')),
        );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Opportunity?> opportunity = ref.watch(
      opportunityByIdProvider(widget.opportunityId),
    );
    final AppUser? user = ref.watch(currentUserProvider);
    final bool isLoading = ref.watch(applicationControllerProvider).isLoading;
    final TextTheme text = Theme.of(context).textTheme;

    ref.listen<AsyncValue<void>>(applicationControllerProvider, (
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
      appBar: AppBar(title: const Text('Apply')),
      body: AsyncValueView<Opportunity?>(
        value: opportunity,
        data: (Opportunity? value) {
          if (value == null || user == null) {
            return const Center(child: Text('Unable to load this opportunity.'));
          }
          return Column(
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
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('Applying for', style: text.bodySmall),
                              const SizedBox(height: 4),
                              Text(value.title, style: text.titleMedium),
                              Text(value.startupName, style: text.bodyMedium),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text('Why are you a great fit?', style: text.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Share what excites you about this role and the '
                          'relevant experience you bring.',
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        LabeledField(
                          label: 'Cover note',
                          controller: _coverController,
                          hint: 'Write a short, specific note...',
                          maxLines: 7,
                          maxLength: 600,
                          validator: (String? v) => Validators.required(
                            v,
                            field: 'A short note',
                          ),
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
                  onPressed: isLoading ? null : () => _submit(value, user),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Submit application'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
