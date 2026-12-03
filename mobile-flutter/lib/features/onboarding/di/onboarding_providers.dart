import 'package:beninconnect/features/onboarding/data/onboarding_content.dart';
import 'package:beninconnect/features/onboarding/domain/entities/onboarding_slide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final onboardingSlidesProvider = Provider<List<OnboardingSlide>>(
  (ref) => OnboardingContent.slides,
);
