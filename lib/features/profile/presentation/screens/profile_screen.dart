import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/user_profile.dart';
import '../controllers/profile_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _genderController = TextEditingController();
  final _occupationController = TextEditingController();
  final _sleepHoursController = TextEditingController();
  final _stressLevelController = TextEditingController();
  final _medicalBackgroundController = TextEditingController();
  bool _seeded = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _occupationController.dispose();
    _sleepHoursController.dispose();
    _stressLevelController.dispose();
    _medicalBackgroundController.dispose();
    super.dispose();
  }

  void _seed(UserProfile? profile) {
    if (_seeded || profile == null) {
      return;
    }
    _seeded = true;
    _nameController.text = profile.name;
    _ageController.text = profile.age > 0 ? profile.age.toString() : '';
    _genderController.text = profile.gender;
    _occupationController.text = profile.occupation;
    _sleepHoursController.text = profile.sleepHours > 0 ? profile.sleepHours.toString() : '';
    _stressLevelController.text = profile.stressLevel > 0 ? profile.stressLevel.toString() : '';
    _medicalBackgroundController.text = profile.medicalBackground ?? '';
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final user = await ref.read(authStateProvider.future);
      if (user == null) {
        throw Exception('auth_required');
      }

      final sleepText = _sleepHoursController.text.trim();
      final stressText = _stressLevelController.text.trim();

      final profile = UserProfile(
        userId: user.id,
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        gender: _genderController.text.trim(),
        occupation: _occupationController.text.trim(),
        sleepHours: sleepText.isEmpty ? 0 : double.parse(sleepText),
        stressLevel: stressText.isEmpty ? 0 : int.parse(stressText),
        medicalBackground: _medicalBackgroundController.text.trim().isEmpty
            ? null
            : _medicalBackgroundController.text.trim(),
      );

      await ref.read(profileControllerProvider).saveProfile(profile);
      if (mounted) {
        context.go('/home');
      }
    } catch (_) {
      setState(() => _error = 'We could not save your profile right now. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String? _optionalSleepValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return Validators.numberInRange(
      value,
      'Sleep hours',
      min: 1,
      max: 16,
    );
  }

  String? _optionalStressValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return Validators.numberInRange(
      value,
      'Stress level',
      min: 1,
      max: 10,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Your profile')),
      body: SafeArea(
        child: profileAsync.when(
          data: (profile) {
            _seed(profile);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Let us save just the basics first.',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'You can add deeper wellness details later after your account is ready. The optional fields below are only there if you want the app to tailor check-ins sooner.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _nameController,
                      label: 'What should we call you?',
                      validator: (value) => Validators.requiredField(value, 'Name'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _ageController,
                      label: 'Your age',
                      keyboardType: TextInputType.number,
                      validator: (value) => Validators.numberInRange(
                        value,
                        'Age',
                        min: 13,
                        max: 120,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _genderController,
                      label: 'How do you identify?',
                      validator: (value) => Validators.requiredField(value, 'Gender'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _occupationController,
                      label: 'What do you mainly do each day?',
                      validator: (value) => Validators.requiredField(value, 'Occupation'),
                    ),
                    const SizedBox(height: 20),
                    const AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Optional for later tailoring',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Most people skip this on the first pass. You can leave it blank and update it later from Settings or after a few check-ins.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _sleepHoursController,
                      label: 'If you know it, how many hours do you usually sleep?',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: _optionalSleepValidator,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _stressLevelController,
                      label: 'How pressured do your days feel lately? (1-10, optional)',
                      keyboardType: TextInputType.number,
                      validator: _optionalStressValidator,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _medicalBackgroundController,
                      label: 'Anything important you want us to keep in mind? (optional)',
                      maxLines: 3,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Continue to the app',
                      onPressed: _save,
                      isLoading: _saving,
                      icon: Icons.arrow_forward_rounded,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'You can edit these details later any time.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const LoadingView(message: 'Loading profile...'),
          error: (error, _) => ErrorStateView(message: error.toString()),
        ),
      ),
    );
  }
}