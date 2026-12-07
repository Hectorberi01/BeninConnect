using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>Suppression d'une publication par son auteur (commentaires et j'aime inclus).</summary>
public sealed record DeleteMyPostCommand(Guid Id) : ICommand<bool>;

/// <summary>Modification par l'auteur ; l'ancienne photo remplacée est effacée du stockage.</summary>
public sealed record UpdatePostCommand(
    Guid Id, string Content, string? ImagePath, PostVisibility Visibility, string? VideoPath = null,
    IReadOnlyList<string>? Images = null, IReadOnlyList<Guid>? Mentions = null)
    : ICommand<PostDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Length(nameof(Content), Content, "La publication", 3, Post.MaxLength)
            .Concat(Rules.ImagePath(nameof(ImagePath), ImagePath))
            .Concat(Rules.VideoPath(nameof(VideoPath), VideoPath))
            .Concat(PostRules.Images(Images));
}
