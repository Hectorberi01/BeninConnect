/// Envois en cours et faits depuis la page « Envoyer à un membre ».
class PostSendState {
  const PostSendState({this.sentTo = const {}, this.sendingTo});

  final Set<String> sentTo;
  final String? sendingTo;
}
