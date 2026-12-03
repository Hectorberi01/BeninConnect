/// État de l'écran de vérification de l'email.
class VerifyEmailState {
  const VerifyEmailState({this.isSubmitting = false, this.error});

  final bool isSubmitting;
  final String? error;
}
