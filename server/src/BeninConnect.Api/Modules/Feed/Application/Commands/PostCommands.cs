using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Commands;

public sealed record CreatePostCommand(
    Guid? CommunityId, string Content, string? ImagePath, PostVisibility Visibility, string? VideoPath = null,
    IReadOnlyList<string>? Images = null, IReadOnlyList<Guid>? Mentions = null)
    : ICommand<PostDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Length(nameof(Content), Content, "La publication", 3, Post.MaxLength)
            .Concat(Rules.ImagePath(nameof(ImagePath), ImagePath))
            .Concat(Rules.VideoPath(nameof(VideoPath), VideoPath))
            .Concat(PostRules.Images(Images));
}

public sealed record ToggleSaveCommand(Guid PostId) : ICommand<SaveStateDto>;

public sealed record PinPostCommand(Guid PostId, bool Pinned) : ICommand<PostDto>;

/// <summary>CommentId null : désépingler.</summary>
public sealed record PinCommentCommand(Guid PostId, Guid? CommentId) : ICommand<PostDto>;

public sealed record ToggleLikeCommand(Guid PostId) : ICommand<PostDto>;

public sealed record SharePostCommand(Guid PostId) : ICommand<PostDto>;

public sealed record ReactToCommentCommand(Guid PostId, Guid CommentId, string Emoji) : ICommand<CommentDto>;

public sealed record AddCommentCommand(Guid PostId, string Content, Guid? ParentId = null, IReadOnlyList<Guid>? Mentions = null) : ICommand<CommentDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Content), Content, "Le commentaire", 1, Comment.MaxLength);
}
