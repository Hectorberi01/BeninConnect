namespace BeninConnect.Modules.Media.Contracts.Dtos;

public sealed record MediaUsage(long Files, long Bytes);

/// <summary>Image, Audio ou File (PDF).</summary>
public sealed record StoredAttachment(string Name, string Kind, string ContentType, long Size);

public sealed record AttachmentContent(Stream Content, long? Length, string ContentType);
