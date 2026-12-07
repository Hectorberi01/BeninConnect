using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Feed.Domain.Posts;

public sealed class Comment : IRaisesDomainEvents
{
    public const int MaxLength = 1000;

    private readonly List<CommentReaction> _reactions = [];
    private readonly DomainEventList _domainEvents = new();

    private Comment()
    {
    }

    public Guid Id { get; private set; }
    public Guid PostId { get; private set; }
    public Guid AuthorId { get; private set; }
    public string Content { get; private set; } = string.Empty;
    public DateTimeOffset CreatedAt { get; private set; }

    /// <summary>Réponse à ce commentaire (un seul niveau : une réponse à une réponse vise le commentaire d'origine).</summary>
    public Guid? ParentId { get; private set; }

    public IReadOnlyList<Guid> MentionIds { get; private set; } = new List<Guid>();

    public IReadOnlyCollection<CommentReaction> Reactions => _reactions;

    /// <summary>Retourne true si le membre a désormais une réaction sur ce commentaire.</summary>
    public bool React(Guid userId, string? emoji, DateTimeOffset now)
    {
        var reacted = Reaction.Toggle(_reactions, userId, emoji, now, value => new CommentReaction(Id, userId, value, now));
        if (reacted && userId != AuthorId)
        {
            _domainEvents.Raise(new CommentReactedBy(this, userId, (emoji ?? string.Empty).Trim()));
        }

        return reacted;
    }

    public bool HasDomainEvents() => _domainEvents.Any();

    public IReadOnlyList<IDomainEvent> PullDomainEvents() => _domainEvents.Pull();

    internal static Comment Create(Guid id, Guid postId, Guid authorId, string content, DateTimeOffset now, Guid? parentId, IEnumerable<Guid>? mentions)
    {
        var text = content.Trim();
        if (text.Length == 0)
        {
            throw new DomainException("Le commentaire est vide.");
        }

        if (text.Length > MaxLength)
        {
            throw new DomainException($"Le commentaire ne doit pas dépasser {MaxLength} caractères.");
        }

        return new Comment
        {
            Id = id, PostId = postId, AuthorId = authorId, Content = text, CreatedAt = now, ParentId = parentId,
            MentionIds = SocialText.Mentions(mentions, authorId)
        };
    }
}
