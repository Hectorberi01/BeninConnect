import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/onboarding/di/onboarding_providers.dart';
import 'package:beninconnect/features/onboarding/presentation/pages/onboarding/logic/onboarding_controller.dart';
import 'package:beninconnect/features/onboarding/presentation/pages/onboarding/widgets/onboarding_navigation_bar.dart';
import 'package:beninconnect/features/onboarding/presentation/pages/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:beninconnect/features/onboarding/presentation/pages/onboarding/widgets/onboarding_skip_button.dart';
import 'package:beninconnect/features/onboarding/presentation/pages/onboarding/widgets/onboarding_slide_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Présentation de l'application (première ouverture).
class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slides = ref.watch(onboardingSlidesProvider);
    final index = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final isLast = index == slides.length - 1;

    Future<void> finish() async {
      await controller.finish();
      if (context.mounted) context.go(AppRoutes.login);
    }

    return Scaffold(
      body: ScreenBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: OnboardingSkipButton(visible: !isLast, onSkip: finish),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: OnboardingSlideView(key: ValueKey(index), slide: slides[index]),
                  ),
                ),
                const SizedBox(height: 20),
                OnboardingPageIndicator(count: slides.length, index: index),
                const SizedBox(height: 20),
                OnboardingNavigationBar(
                  canGoBack: index > 0,
                  isLast: isLast,
                  onPrevious: controller.previous,
                  onNext: isLast ? finish : controller.next,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
