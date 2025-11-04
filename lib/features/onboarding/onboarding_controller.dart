import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/data/repo/profile_repo.dart';

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, void>(OnboardingController.new);

class OnboardingController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> submit({
    required String? name,
    required Sex sex,
    required int? ageYears,
    required double heightCm,
    required double weightKg,
    required ActivityLevel activityLevel,
  }) async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(profileRepositoryProvider);
      await repo.saveProfile(
        name: name,
        sex: sex,
        ageYears: ageYears,
        heightCm: heightCm,
        weightKg: weightKg,
        activityLevel: activityLevel,
      );
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
