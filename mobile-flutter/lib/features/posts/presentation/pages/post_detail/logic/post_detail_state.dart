import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// État de la page d'une publication et de ses commentaires.
class PostDetailState {
  const PostDetailState({
    this.status = LoadStatus.loading,
    this.post,
    this.communityName,
    this.comments = const [],
    this.users = const {},
    this.expandedThreads = const {},
    this.replyTo,
    this.chosenMentions = const [],
    this.isSending = false,
    this.sendError,
    this.errorMessage,
  });

  final LoadStatus status;
  final Post? post;
  final String? communityName;
  final List<Comment> comments;

  /// Auteur de la publication et des commentaires, par id.
  final Map<String, User> users;
  final Set<String> expandedThreads;

  /// Commentaire auquel on répond.
  final Comment? replyTo;

  /// Membres mentionnés dans le brouillon.
  final List<MentionTarget> chosenMentions;
  final bool isSending;
  final String? sendError;
  final String? errorMessage;

  /// replyTo est une fonction pour pouvoir le remettre à null.
  PostDetailState copyWith({
    LoadStatus? status,
    Post? post,
    String? communityName,
    List<Comment>? comments,
    Map<String, User>? users,
    Set<String>? expandedThreads,
    Comment? Function()? replyTo,
    List<MentionTarget>? chosenMentions,
    bool? isSending,
    String? sendError,
    String? errorMessage,
  }) {
    return PostDetailState(
      status: status ?? this.status,
      post: post ?? this.post,
      communityName: communityName ?? this.communityName,
      comments: comments ?? this.comments,
      users: users ?? this.users,
      expandedThreads: expandedThreads ?? this.expandedThreads,
      replyTo: replyTo == null ? this.replyTo : replyTo(),
      chosenMentions: chosenMentions ?? this.chosenMentions,
      isSending: isSending ?? this.isSending,
      sendError: sendError,
      errorMessage: errorMessage,
    );
  }
}
