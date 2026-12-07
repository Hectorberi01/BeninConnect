namespace BeninConnect.Modules.Messaging.Application.Dtos;

/// <summary>État du chiffrement des messages existants (console).</summary>
public sealed record MessageEncryptionStatusDto(
    int TotalMessages, int PlainMessages, bool Running, int Processed, DateTimeOffset? StartedAt, DateTimeOffset? FinishedAt, string? Error,
    string? StartedBy);
