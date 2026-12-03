import 'package:beninconnect/features/onboarding/domain/entities/onboarding_slide.dart';

/// Contenu de la présentation.
abstract final class OnboardingContent {
  static const slides = [
    OnboardingSlide(
      title: 'Connectez-vous à votre communauté',
      description:
          "Retrouvez les Béninoises et Béninois de votre ville, de votre pays d'accueil et du monde entier.",
      imagePath: 'Onboarding/onboarding_1.jpg',
    ),
    OnboardingSlide(
      title: 'Partagez vos expériences et découvrez les événements',
      description:
          'Publiez, commentez, échangez des conseils et participez aux rencontres près de chez vous.',
      imagePath: 'Onboarding/onboarding_2.jpg',
    ),
    OnboardingSlide(
      title: 'Développez votre réseau partout dans le monde',
      description:
          'Études, emploi, entrepreneuriat, retour au pays : avancez avec le soutien de la diaspora.',
      imagePath: 'Onboarding/onboarding_3.jpg',
    ),
  ];
}
