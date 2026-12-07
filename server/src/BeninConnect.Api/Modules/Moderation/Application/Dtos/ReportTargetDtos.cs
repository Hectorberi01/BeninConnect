using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Moderation.Application;

/// <summary>Aperçu d'une cible pour la console : texte, auteur ou propriétaire, publication liée.</summary>
public sealed record TargetPreview(string Text, Guid? AuthorId, Guid? PostId);
