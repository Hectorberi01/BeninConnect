namespace BeninConnect.Modules.Media.Application.Dtos;

/// <summary>Photo stockée : contenu à relayer, ou URL publique vers laquelle rediriger.</summary>
public sealed record StoredImage(Stream? Content, long? Length, string ContentType, string? RedirectUrl);

/// <summary>Partie d'un fichier (requête HTTP Range, indispensable à la lecture vidéo sur iOS).</summary>
public sealed record StoredRange(Stream Content, long From, long To, long Total, string ContentType);

public sealed record StoredFile(string Name, long Size, DateTimeOffset LastModified);

public sealed record MediaResponse(string Path);
