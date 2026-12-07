using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Moderation.Application.Dtos;

/// <summary>Aperçu d'une cible pour la console : texte, auteur ou propriétaire, publication liée.</summary>
public sealed record TargetPreview(string Text, Guid? AuthorId, Guid? PostId);
