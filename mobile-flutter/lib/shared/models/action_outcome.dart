/// Résultat d'une action secondaire à annoncer par un message (ex. « Renvoyer le code »).
class ActionOutcome {
  const ActionOutcome.success(this.message) : isSuccess = true;
  const ActionOutcome.failure(this.message) : isSuccess = false;

  final bool isSuccess;
  final String message;
}
