import 'package:beninconnect/features/onboarding/di/onboarding_providers.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, int>(OnboardingController.new);

/// Étape affichée (index) et fin de la présentation.
class OnboardingController extends Notifier<int> {
  @override
  int build() => 0;

  int get _count => ref.read(onboardingSlidesProvider).length;

  bool get isLast => state == _count - 1;

  void next() {
    if (!isLast) state++;
  }

  void previous() {
    if (state > 0) state--;
  }

  Future<void> finish() =>
      ref.read(preferencesControllerProvider.notifier).completeOnboarding();
}
