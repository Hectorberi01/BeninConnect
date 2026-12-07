/// Réponse à une demande (segment de l'URL).
enum RequestAction {
  accept('accept'),
  decline('decline'),
  complete('complete'),
  cancel('cancel');

  const RequestAction(this.apiValue);

  final String apiValue;
}
