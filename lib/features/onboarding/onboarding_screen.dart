import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/features/onboarding/onboarding_controller.dart';

class OnboardingFormScreen extends ConsumerStatefulWidget {
  const OnboardingFormScreen({super.key});

  @override
  ConsumerState<OnboardingFormScreen> createState() => _OnboardingFormScreenState();
}

class _OnboardingFormScreenState extends ConsumerState<OnboardingFormScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  Sex _sex = Sex.male;
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _ageController = TextEditingController();
  ActivityLevel _activity = ActivityLevel.sedentary;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final isLoading = state.isLoading;

    return Scaffold(
      body: StaticBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Complete Your Profile',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Personal Information',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  
                                  TextFormField(
                                    controller: _nameController,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Name (optional)',
                                      labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  DropdownButtonFormField<Sex>(
                                    initialValue: _sex,
                                    dropdownColor: const Color(0xFF2A2A2A),
                                    items: Sex.values
                                        .map((e) => DropdownMenuItem(
                                              value: e,
                                              child: Text(
                                                e.name.toUpperCase(),
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (v) => setState(() => _sex = v ?? _sex),
                                    decoration: const InputDecoration(
                                      labelText: 'Sex',
                                      labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  TextFormField(
                                    controller: _heightController,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Height (cm)',
                                      labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                                    ),
                                    validator: (v) => (v == null || double.tryParse(v) == null)
                                        ? 'Enter height in cm'
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  TextFormField(
                                    controller: _weightController,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Weight (kg)',
                                      labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                                    ),
                                    validator: (v) => (v == null || double.tryParse(v) == null)
                                        ? 'Enter weight in kg'
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  TextFormField(
                                    controller: _ageController,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Age (years)',
                                      labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                                    ),
                                    validator: (v) => (v == null || int.tryParse(v) == null)
                                        ? 'Enter age in years'
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  DropdownButtonFormField<ActivityLevel>(
                                    initialValue: _activity,
                                    dropdownColor: const Color(0xFF2A2A2A),
                                    items: ActivityLevel.values
                                        .map((e) => DropdownMenuItem(
                                              value: e,
                                              child: Text(
                                                e.name.toUpperCase(),
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (v) => setState(() => _activity = v ?? _activity),
                                    decoration: const InputDecoration(
                                      labelText: 'Activity Level',
                                      labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  
                                  SizedBox(
                                    width: double.infinity,
                                    height: 56,
                                    child: FilledButton(
                                      onPressed: isLoading
                                          ? null
                                          : () async {
                                              if (!_formKey.currentState!.validate()) return;
                                              await ref
                                                  .read(onboardingControllerProvider.notifier)
                                                  .submit(
                                                    name: _nameController.text.isEmpty
                                                        ? null
                                                        : _nameController.text,
                                                    sex: _sex,
                                                    ageYears: int.tryParse(_ageController.text),
                                                    heightCm: double.parse(_heightController.text),
                                                    weightKg: double.parse(_weightController.text),
                                                    activityLevel: _activity,
                                                  );
                                              if (context.mounted) {
                                                Navigator.of(context).pop();
                                              }
                                            },
                                      child: isLoading
                                          ? const CircularProgressIndicator(
                                              color: Colors.black,
                                            )
                                          : const Text(
                                              'Complete Setup',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}