import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_part.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reconnaît hashtag, mention connue et lien', () {
    final parts = SocialTextParser.parse(
      'Merci @Ada Kossou pour #Cotonou, voir https://monbenin.com/a.',
      mentioned: const [(id: 'u1', displayName: 'Ada Kossou')],
    );

    expect(parts.whereType<MentionPart>().single.userId, 'u1');
    expect(parts.whereType<TagPart>().single.tag, 'cotonou');
    expect(parts.whereType<LinkPart>().single.url, 'https://monbenin.com/a');
  });

  test('ignore # et @ collés à un mot', () {
    final parts = SocialTextParser.parse('mail@test.com C#1');
    expect(parts.whereType<PlainPart>().map((p) => p.text).join(), 'mail@test.com C#1');
  });

  test('hashtag de 2 à 40 caractères', () {
    expect(SocialTextParser.parse('#a').whereType<TagPart>(), isEmpty);
    expect(SocialTextParser.parse('#ok').whereType<TagPart>().single.tag, 'ok');
  });

  test('accents dans les hashtags', () {
    expect(SocialTextParser.parse('#Béninoise').whereType<TagPart>().single.tag, 'béninoise');
  });

  test('mention inconnue : texte simple', () {
    expect(SocialTextParser.parse('Salut @Inconnu').whereType<MentionPart>(), isEmpty);
  });

  test('normalisation des hashtags', () {
    expect(SocialTextParser.normalizeTag(' ##Lyon '), 'lyon');
  });
}
