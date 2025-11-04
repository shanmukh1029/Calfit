import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/data/repo/profile_repo.dart' hide UserProfile;
import 'package:calfit/services/export_service.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/widgets/optimized_glass_nav_bar.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/widgets/theme_selector_widget.dart';
import 'package:calfit/features/auth/login_screen.dart';
import 'package:calfit/services/photo_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:calfit/data/db/app_database.dart';
import 'package:calfit/features/settings/api_setup_screen.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/widgets/calorie_chart_widget.dart';

final _currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  try {
    return await ref.read(profileRepositoryProvider).getProfile();
  } catch (e) {
    return null;
  }
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  Sex _sex = Sex.male;
  ActivityLevel _activity = ActivityLevel.sedentary;
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _loadAvatar() async {
    final authService = ref.read(authServiceProvider);
    final user = await authService.getCurrentUser();
    final userId = user?.id;
    if (userId == null) return;
    try {
      final Database db = await ref.read(databaseProvider.future);
      final rows = await db.query('users', columns: ['profile_image_url'], where: 'id = ?', whereArgs: [userId]);
      if (rows.isNotEmpty && mounted) {
        final imagePath = rows.first['profile_image_url'] as String?;
        // Only set the path if the file actually exists
        if (imagePath != null && File(imagePath).existsSync()) {
          setState(() => _avatarPath = imagePath);
        } else {
          setState(() => _avatarPath = null);
        }
      }
    } catch (_) {
      // users table may not exist yet in some demo runs; ignore
    }
  }

  Future<void> _changeAvatar() async {
    final authService = ref.read(authServiceProvider);
    final user = await authService.getCurrentUser();
    final userId = user?.id;
    if (userId == null) return;
    final path = await ref.read(photoServiceProvider).pickAndCompress();
    if (path == null) return;
    try {
      final Database db = await ref.read(databaseProvider.future);
      await db.update('users', {'profile_image_url': path}, where: 'id = ?', whereArgs: [userId]);
    } catch (_) {
      // If table missing, ignore silently
    }
    if (!mounted) return;
    setState(() => _avatarPath = path);
  }

  @override
  Widget build(BuildContext context) {
    final asyncProfile = ref.watch(_currentUserProfileProvider);

    return asyncProfile.when(
      loading: () => const Scaffold(
        body: StaticBackground(
          child: Center(
            child: CircularProgressIndicator(
              color: Color(0xFF00D4FF),
            ),
          ),
        ),
      ),
      error: (e, _) => Scaffold(
        body: StaticBackground(
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1,
                          ),
                          boxShadow: AppColors.cardShadow,
                        ),
                        child: IconButton(
                          onPressed: () => context.go('/'),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Profile & Settings',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.getTextMuted(context),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Unable to load profile',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please try again later',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () {
                            ref.invalidate(_currentUserProfileProvider);
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const OptimizedGlassNavBar(currentIndex: 3),
      ),
      data: (profile) {
        if (profile != null) {
          _name.text = profile.name ?? '';
          _height.text = profile.heightCm.toString();
          _weight.text = profile.weightKg.toString();
          _sex = profile.sex;
          _activity = profile.activityLevel;
        } else {
          // Set default values for new users
          if (_name.text.isEmpty) _name.text = '';
          if (_height.text.isEmpty) _height.text = '170';
          if (_weight.text.isEmpty) _weight.text = '70';
        }
        
        return Scaffold(
          body: StaticBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.getBorder(context),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: IconButton(
                            onPressed: () => context.go('/'),
                            icon: Icon(
                              Icons.arrow_back,
                              color: AppColors.getTextPrimary(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Profile & Settings',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getTextPrimary(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Profile Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.getCardBackground(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.getBorder(context),
                              width: 1,
                            ),
                            boxShadow: AppColors.getCardShadow(context),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Avatar
                              Center(
                                child: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 44,
                                      backgroundColor: AppColors.getSurface(context),
                                      backgroundImage: _avatarPath == null || !File(_avatarPath!).existsSync()
                                          ? null
                                          : FileImage(File(_avatarPath!)) as ImageProvider?,
                                      child: _avatarPath == null || !File(_avatarPath!).existsSync()
                                          ? Icon(Icons.person, size: 42, color: AppColors.getTextMuted(context))
                                          : null,
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: GestureDetector(
                                        onTap: _changeAvatar,
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: AppColors.accent,
                                            shape: BoxShape.circle,
                                            boxShadow: AppColors.buttonShadow,
                                          ),
                                          child: const Icon(Icons.edit, size: 16, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Personal Information',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getTextPrimary(context),
                                ),
                              ),
                              const SizedBox(height: 20),
                              
                              TextField(
                                controller: _name,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: const InputDecoration(
                                  labelText: 'Name',
                                  labelStyle: TextStyle(color: AppColors.accent),
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              DropdownButtonFormField<Sex>(
                                initialValue: _sex,
                                dropdownColor: AppColors.getCardBackground(context),
                                items: Sex.values
                                    .map((e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(
                                            e.name.toUpperCase(),
                                            style: TextStyle(color: AppColors.getTextPrimary(context)),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) => setState(() => _sex = v ?? _sex),
                                decoration: const InputDecoration(
                                  labelText: 'Sex',
                                  labelStyle: TextStyle(color: AppColors.accent),
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              TextField(
                                controller: _height,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: const InputDecoration(
                                  labelText: 'Height (cm)',
                                  labelStyle: TextStyle(color: AppColors.accent),
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              TextField(
                                controller: _weight,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: const InputDecoration(
                                  labelText: 'Weight (kg)',
                                  labelStyle: TextStyle(color: AppColors.accent),
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              DropdownButtonFormField<ActivityLevel>(
                                initialValue: _activity,
                                dropdownColor: AppColors.getCardBackground(context),
                                items: ActivityLevel.values
                                    .map((e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(
                                            e.name.toUpperCase(),
                                            style: TextStyle(color: AppColors.getTextPrimary(context)),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) => setState(() => _activity = v ?? _activity),
                                decoration: const InputDecoration(
                                  labelText: 'Activity Level',
                                  labelStyle: TextStyle(color: AppColors.accent),
                                ),
                              ),
                              const SizedBox(height: 24),
                              
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () async {
                                    // Validate input
                                    final height = double.tryParse(_height.text);
                                    final weight = double.tryParse(_weight.text);
                                    
                                    if (height == null || height <= 0) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Please enter a valid height'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                      return;
                                    }
                                    
                                    if (weight == null || weight <= 0) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Please enter a valid weight'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                      return;
                                    }
                                    
                                    try {
                                      await ref.read(profileRepositoryProvider).saveProfile(
                                            name: _name.text.isEmpty ? null : _name.text,
                                            sex: _sex,
                                            ageYears: 30,
                                            heightCm: height,
                                            weightKg: weight,
                                            activityLevel: _activity,
                                          );
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Profile saved successfully!'),
                                          backgroundColor: Color(0xFF10B981),
                                        ),
                                      );
                                      // Refresh the profile data
                                      ref.invalidate(_currentUserProfileProvider);
                                      // Also refresh the profile repository cache
                                      ref.invalidate(profileRepositoryProvider);
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Error saving profile: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Save Profile'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Theme Settings Card
                        const ThemeSelectorWidget(),
                        
                        const SizedBox(height: 24),
                        
                        // API Settings Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.getCardBackground(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.getBorder(context),
                              width: 1,
                            ),
                            boxShadow: AppColors.getCardShadow(context),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Food Recognition',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getTextPrimary(context),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Configure APIs for better food recognition accuracy',
                                style: TextStyle(
                                  color: AppColors.getTextSecondary(context),
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const APISetupScreen(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.api),
                                  label: const Text('API Setup'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Calorie Chart
                        const CalorieChartWidget(),
                        
                        const SizedBox(height: 24),
                        
                        // Logout Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Account',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getTextPrimary(context),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Sign out of your account. You can sign back in anytime.',
                                style: TextStyle(
                                  color: AppColors.getTextSecondary(context),
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () async {
                                    final authService = ref.read(authServiceProvider);
                                    await authService.logout();
                                    if (mounted) {
                                      context.go('/login');
                                    }
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Sign Out'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const OptimizedGlassNavBar(currentIndex: 3),
        );
      },
    );
  }
}