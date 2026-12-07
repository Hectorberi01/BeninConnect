/// Morceau d'un texte : texte simple, #hashtag, @mention ou lien.
sealed class SocialTextPart {
  const SocialTextPart(this.text);

  final String text;
}

class PlainPart extends SocialTextPart {
  const PlainPart(super.text);
}

class TagPart extends SocialTextPart {
  const TagPart(super.text, {required this.tag});

  /// Sans #, en minuscules.
  final String tag;
}

class MentionPart extends SocialTextPart {
  const MentionPart(super.text, {required this.userId});

  final String userId;
}

class LinkPart extends SocialTextPart {
  const LinkPart(super.text, {required this.url});

  final String url;
}
