using System.Linq.Expressions;
using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Feed.Domain.Posts;

public sealed class Post : IRaisesDomainEvents
{
    /// <summary>Même valeur que FeedLimits.PostMaxLength (contrat), vérifiée par un test : le domaine ne voit pas les Contracts.</summary>
    public const int MaxLength = 2000;
    public const int MaxImages = 10;
    public const int MaxPinned = 3;

    /// <summary>Visible hors de l'application (page de partage) : publique et non masquée.</summary>
    public static readonly Expression<Func<Post, bool>> IsPubliclyVisible = p => !p.IsHidden && p.Visibility == PostVisibility.Public;

    private readonly DomainEventList _domainEvents = new();
    private readonly List<PostLike> _likes = [];

    private Post()
    {
    }

    public Guid Id { get; private set; }
    public Guid AuthorId { get; private set; }
    public Guid? CommunityId { get; private set; }
    public string Content { get; private set; } = string.Empty;
    /// <summary>Photo, ou miniature de la vidéo.</summary>
    public string? ImagePath { get; private set; }
    public string? VideoPath { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public PostVisibility Visibility { get; private set; }
    public int CommentCount { get; private set; }
    public int ShareCount { get; private set; }
    public bool IsHidden { get; private set; }
    public string? HiddenReason { get; private set; }
    public DateTimeOffset? EditedAt { get; private set; }

    /// <summary>Photos du carrousel, dans l'ordre (ImagePath = la première, pour l'aperçu).</summary>
    public IReadOnlyList<string> Images { get; private set; } = new List<string>();

    /// <summary>Hashtags du texte, en minuscules.</summary>
    public IReadOnlyList<string> Tags { get; private set; } = new List<string>();

    public IReadOnlyList<Guid> MentionIds { get; private set; } = new List<Guid>();

    /// <summary>Épinglée en haut du profil de l'auteur.</summary>
    public DateTimeOffset? PinnedAt { get; private set; }

    /// <summary>Commentaire épinglé par l'auteur sous sa publication.</summary>
    public Guid? PinnedCommentId { get; private set; }

    /// <summary>Masquée par la modération : invisible pour les membres, conservée pour l'historique.</summary>
    public void Hide(string reason)
    {
        IsHidden = true;
        HiddenReason = string.IsNullOrWhiteSpace(reason) ? "Contenu masqué par la modération" : reason.Trim();
    }

    public void Unhide()
    {
        IsHidden = false;
        HiddenReason = null;
    }

    public void CommentRemoved() => CommentCount = Math.Max(0, CommentCount - 1);

    /// <summary>Communauté supprimée : la publication reste, hors communauté.</summary>
    public void DetachFromCommunity() => CommunityId = null;

    public IReadOnlyCollection<PostLike> Likes => _likes;

    public static Post Create(
        Guid id, Guid authorId, Guid? communityId, string content, string? imagePath, PostVisibility visibility, DateTimeOffset now, string? videoPath = null,
        IReadOnlyList<string>? images = null, IEnumerable<Guid>? mentions = null)
    {
        var text = Validate(content, visibility, communityId);
        var post = new Post
        {
            Id = id,
            AuthorId = authorId,
            CommunityId = communityId,
            Content = text,
            VideoPath = videoPath,
            Visibility = visibility,
            CreatedAt = now,
            Tags = SocialText.Tags(text),
            MentionIds = SocialText.Mentions(mentions, authorId)
        };
        post.SetMedia(imagePath, videoPath, images);
        if (post.MentionIds.Count > 0)
        {
            post._domainEvents.Raise(new MembersMentionedInPost(post, post.MentionIds));
        }

        return post;
    }

    /// <summary>Modification par l'auteur : texte, photos ou vidéo, visibilité (la communauté ne change pas).</summary>
    public void Edit(string content, string? imagePath, PostVisibility visibility, DateTimeOffset now, string? videoPath = null,
        IReadOnlyList<string>? images = null, IEnumerable<Guid>? mentions = null)
    {
        var text = Validate(content, visibility, CommunityId);
        var before = (Content, ImagePath, VideoPath, Visibility, string.Join('|', Images), string.Join('|', MentionIds));
        var previousFiles = MediaFiles();
        var previousMentions = MentionIds;
        Content = text;
        Visibility = visibility;
        Tags = SocialText.Tags(text);
        MentionIds = SocialText.Mentions(mentions, AuthorId);
        SetMedia(imagePath, videoPath, images);
        if (before != (Content, ImagePath, VideoPath, Visibility, string.Join('|', Images), string.Join('|', MentionIds)))
        {
            EditedAt = now;
        }

        if (previousFiles.Except(MediaFiles()).ToList() is { Count: > 0 } replaced)
        {
            _domainEvents.Raise(new PostFilesReleased(this, replaced));
        }

        if (MentionIds.Except(previousMentions).ToList() is { Count: > 0 } added)
        {
            _domainEvents.Raise(new MembersMentionedInPost(this, added));
        }
    }

    /// <summary>Fichiers envoyés par le membre (photos ou miniature, vidéo), à effacer avec la publication.</summary>
    public IReadOnlyList<string> MediaFiles() => new[] { ImagePath, VideoPath }.Concat(Images).OfType<string>().Distinct().ToList();

    /// <summary>Avant la suppression (auteur, modération, compte supprimé) : ses fichiers sont libérés avec elle.</summary>
    public void Delete()
    {
        if (MediaFiles() is { Count: > 0 } files)
        {
            _domainEvents.Raise(new PostFilesReleased(this, files));
        }
    }

    /// <summary>
    /// Vidéo : ImagePath = miniature, pas de carrousel. Sinon, Images (jusqu'à 10) ; ImagePath = la première.
    /// Un seul ImagePath sans Images (anciennes versions de l'app) devient un carrousel d'une photo.
    /// </summary>
    private void SetMedia(string? imagePath, string? videoPath, IReadOnlyList<string>? images)
    {
        VideoPath = videoPath;
        if (videoPath is not null)
        {
            ImagePath = imagePath;
            Images = new List<string>();
            return;
        }

        var list = (images is { Count: > 0 } ? images : imagePath is null ? [] : [imagePath])
            .Where(i => !string.IsNullOrWhiteSpace(i)).Distinct().ToList();
        if (list.Count > MaxImages)
        {
            throw new DomainException($"Une publication contient au plus {MaxImages} photos.");
        }

        Images = list;
        ImagePath = list.FirstOrDefault();
    }

    /// <summary>L'auteur épingle ou désépingle sa publication en haut de son profil.</summary>
    public void Pin(DateTimeOffset now) => PinnedAt ??= now;

    public void Unpin() => PinnedAt = null;

    public void PinComment(Guid? commentId) => PinnedCommentId = commentId;

    private static string Validate(string content, PostVisibility visibility, Guid? communityId)
    {
        var text = content.Trim();
        if (text.Length < 3)
        {
            throw new DomainException("La publication doit contenir au moins 3 caractères.");
        }

        if (text.Length > MaxLength)
        {
            throw new DomainException($"La publication ne doit pas dépasser {MaxLength} caractères.");
        }

        if (visibility == PostVisibility.CommunityMembers && communityId is null)
        {
            throw new DomainException("Choisissez une communauté pour une publication réservée aux membres.");
        }

        return text;
    }

    /// <summary>Retourne true si la publication est désormais aimée.</summary>
    public bool ToggleLike(Guid userId, DateTimeOffset now)
    {
        var existing = _likes.FirstOrDefault(l => l.UserId == userId);
        if (existing is not null)
        {
            _likes.Remove(existing);
            return false;
        }

        _likes.Add(new PostLike(Id, userId, now));
        if (userId != AuthorId)
        {
            _domainEvents.Raise(new PostLikedBy(this, userId));
        }

        return true;
    }

    public void Share() => ShareCount++;

    /// <param name="parentAuthorId">Auteur du commentaire auquel celui-ci répond (prévenu de la réponse).</param>
    public Comment AddComment(Guid id, Guid authorId, string content, DateTimeOffset now, Guid? parentId = null, IEnumerable<Guid>? mentions = null,
        Guid? parentAuthorId = null)
    {
        var comment = Comment.Create(id, Id, authorId, content, now, parentId, mentions);
        CommentCount++;
        _domainEvents.Raise(new CommentAdded(this, comment, parentAuthorId));
        return comment;
    }

    public bool HasDomainEvents() => _domainEvents.Any();

    public IReadOnlyList<IDomainEvent> PullDomainEvents() => _domainEvents.Pull();

    /// <summary>Jeu de démonstration : compteurs initiaux.</summary>
    public void SeedCounters(int commentCount, int shareCount)
    {
        CommentCount = commentCount;
        ShareCount = shareCount;
    }

    public void SeedCreatedAt(DateTimeOffset createdAt) => CreatedAt = createdAt;
}
