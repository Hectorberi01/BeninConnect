import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_list_patcher.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_share_message.dart';
import 'package:flutter_test/flutter_test.dart';

import '../post_fixture.dart';

void main() {
  final posts = [postFixture(id: 'p1'), postFixture(id: 'p2', authorId: 'a2')];

  test('publication modifiée : remplacée à sa place', () {
    final patched = PostListPatcher.apply(posts, PostChanged(postFixture(id: 'p2', authorId: 'a2', shares: 3)));
    expect(patched.map((p) => p.shareCount), [0, 3]);
  });

  test('publication supprimée : retirée', () {
    expect(PostListPatcher.apply(posts, const PostRemoved('p1')).map((p) => p.id), ['p2']);
  });

  test('auteur bloqué : ses publications disparaissent', () {
    expect(PostListPatcher.apply(posts, const AuthorHidden('a2')).map((p) => p.id), ['p1']);
  });

  test('publication absente de la liste : liste inchangée', () {
    expect(PostListPatcher.apply(posts, PostChanged(postFixture(id: 'p9'))).length, 2);
  });

  test('partage : extrait limité à 200 caractères et lien public', () {
    final message = PostShareMessage.build(postFixture(content: 'a' * 250), 'Ada Kossou');
    expect(message, startsWith('Ada Kossou sur BéninConnect :'));
    expect(message, contains('${'a' * 200}…'));
    expect(message, endsWith('https://monbenin.com/post/p1'));
  });
}
