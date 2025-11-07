import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/services/profile_service.dart';

class ProfileCompletionScreen extends ConsumerStatefulWidget {
  const ProfileCompletionScreen({super.key});

  @override
  ConsumerState<ProfileCompletionScreen> createState() => _ProfileCompletionScreenState();
}

class _ProfileCompletionScreenState extends ConsumerState<ProfileCompletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _calorieGoalController = TextEditingController();

  Sex _selectedSex = Sex.male;
  DateTime? _selectedBirthdate;
  ActivityLevel _selectedActivityLevel = ActivityLevel.moderatelyActive;
  bool _isLoading = false;

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _calorieGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.getTextPrimary(context),
        automaticallyImplyLeading: false, // Remove back button since this is required
      ),
      body: StaticBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.person_add,
                          size: 64,
                          color: AppColors.accent,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Let\'s Complete Your Profile',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Help us personalize your CalFit experience',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.getTextSecondary(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Basic Information
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Basic Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Sex Selection
                        Text(
                          'Sex',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: Sex.values.map((sex) {
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(
                                    sex.name.toUpperCase(),
                                    style: TextStyle(
                                      color: _selectedSex == sex 
                                        ? Colors.black 
                                        : AppColors.getTextPrimary(context),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  selected: _selectedSex == sex,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() {
                                        _selectedSex = sex;
                                      });
                                    }
                                  },
                                  selectedColor: AppColors.accent,
                                  backgroundColor: AppColors.getSurface(context),
                                  side: BorderSide(
                                    color: _selectedSex == sex 
                                      ? AppColors.accent 
                                      : AppColors.getTextSecondary(context),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),

                        // Birthdate Selection
                        Text(
                          'Date of Birth',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _selectBirthdate,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.getTextSecondary(context)),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, color: AppColors.accent),
                                const SizedBox(width: 12),
                                Text(
                                  _selectedBirthdate != null
                                    ? '${_selectedBirthdate!.day}/${_selectedBirthdate!.month}/${_selectedBirthdate!.year}'
                                    : 'Select your date of birth',
                                  style: TextStyle(
                                    color: _selectedBirthdate != null
                                      ? AppColors.getTextPrimary(context)
                                      : AppColors.getTextSecondary(context),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Physical Information
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Physical Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _heightController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Height (cm)',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  hintText: '170',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  prefixIcon: const Icon(Icons.height, color: AppColors.accent),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Height is required';
                                  }
                                  final height = double.tryParse(value);
                                  if (height == null || height < 50 || height > 300) {
                                    return 'Enter valid height (50-300 cm)';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _weightController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Weight (kg)',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  hintText: '70',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  prefixIcon: const Icon(Icons.monitor_weight, color: AppColors.accent),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Weight is required';
                                  }
                                  final weight = double.tryParse(value);
                                  if (weight == null || weight < 20 || weight > 500) {
                                    return 'Enter valid weight (20-500 kg)';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Activity Level
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Activity Level',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 16),

                        DropdownButtonFormField<ActivityLevel>(
                          value: _selectedActivityLevel,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            prefixIcon: const Icon(Icons.fitness_center, color: AppColors.accent),
                          ),
                          dropdownColor: AppColors.getSurface(context),
                          style: TextStyle(color: AppColors.getTextPrimary(context)),
                          items: ActivityLevel.values.map((level) {
                            String description;
                            switch (level) {
                              case ActivityLevel.sedentary:
                                description = 'Sedentary (little/no exercise)';
                                break;
                              case ActivityLevel.lightlyActive:
                                description = 'Lightly Active (light exercise 1-3 days/week)';
                                break;
                              case ActivityLevel.moderatelyActive:
                                description = 'Moderately Active (moderate exercise 3-5 days/week)';
                                break;
                              case ActivityLevel.veryActive:
                                description = 'Very Active (hard exercise 6-7 days/week)';
                                break;
                              case ActivityLevel.extraActive:
                                description = 'Extra Active (very hard exercise, physical job)';
                                break;
                            }
                            return DropdownMenuItem(
                              value: level,
                              child: Text(
                                description,
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedActivityLevel = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Daily Calorie Goal
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Calorie Goal',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'We\'ll calculate a recommended goal, but you can customize it',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _calorieGoalController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: AppColors.getTextPrimary(context)),
                          decoration: InputDecoration(
                            labelText: 'Daily Calories',
                            labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                            hintText: '2000',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            prefixIcon: const Icon(Icons.local_fire_department, color: AppColors.accent),
                            suffixText: 'kcal',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Daily calorie goal is required';
                            }
                            final calories = int.tryParse(value);
                            if (calories == null || calories < 800 || calories > 5000) {
                              return 'Enter valid calorie goal (800-5000)';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _handleSave,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              'Complete Profile',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Skip Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _handleSkip,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.accent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        'Skip for now',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Skip explanation
                  Text(
                    'You can complete your profile later from the Profile tab',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.getTextSecondary(context),
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectBirthdate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthdate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)), // At least 13 years old
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.accent,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedBirthdate = picked;
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedBirthdate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your date of birth'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final profileService = ref.read(profileServiceProvider);

      final success = await profileService.updateProfile(
        sex: _selectedSex,
        birthdate: _selectedBirthdate!,
        heightCm: double.parse(_heightController.text),
        weightKg: double.parse(_weightController.text),
        activityLevel: _selectedActivityLevel,
        dailyCalorieGoal: int.parse(_calorieGoalController.text),
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to home screen
        context.go('/');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleSkip() {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.getSurface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Skip Profile Setup?',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'You can always complete your profile later from the Profile tab. Some features may be limited without this information.',
            style: TextStyle(
              color: AppColors.getTextSecondary(context),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to home screen
                context.go('/');
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
              ),
              child: const Text('Skip'),
            ),
          ],
        );
      },
    );
  }
}