import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/models/models.dart';

class ProfileRepository {
  Future<UserProfile> getProfile() async {
    // Mock profile data for now - this should be replaced with actual API calls
    return const UserProfile(
      id: 1,
      userId: 'demo_user',
      name: 'Demo User',
      sex: Sex.male,
      birthdate: null,
      heightCm: 175.0,
      weightKg: 70.0,
      activityLevel: ActivityLevel.moderatelyActive,
      dailyCalorieGoal: 2000,
    );
  }

  Future<void> updateProfile(UserProfile profile) async {
    // TODO: Implement profile update with MongoDB API
  }

  Future<void> saveProfile({
    required String? name,
    required dynamic sex,
    required int? ageYears,
    required double heightCm,
    required double weightKg,
    required dynamic activityLevel,
  }) async {
    // Create UserProfile object from parameters
    Sex sexEnum;
    if (sex is Sex) {
      sexEnum = sex;
    } else if (sex is String) {
      sexEnum = sex == 'male' ? Sex.male : Sex.female;
    } else {
      sexEnum = Sex.male; // default
    }
    
    ActivityLevel activityLevelEnum;
    if (activityLevel is ActivityLevel) {
      activityLevelEnum = activityLevel;
    } else {
      activityLevelEnum = ActivityLevel.values.firstWhere(
        (level) => level.toString().split('.').last == activityLevel.toString().split('.').last,
        orElse: () => ActivityLevel.moderatelyActive,
      );
    }
    
    final profile = UserProfile(
      id: 1, // This should come from auth service
      userId: 'demo_user',
      name: name,
      sex: sexEnum,
      birthdate: ageYears != null ? DateTime.now().subtract(Duration(days: ageYears * 365)) : null,
      heightCm: heightCm,
      weightKg: weightKg,
      activityLevel: activityLevelEnum,
      dailyCalorieGoal: 2000,
    );
    
    await updateProfile(profile);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});