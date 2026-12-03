namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>Événement d'intégration enregistré avant sa distribution. HandledBy : abonnés déjà passés, jamais rejoués.</summary>
public sealed class OutboxMessage
{
    public const int MaxAttempts = 10;

    /// <summary>Délai laissé à la distribution immédiate (dans la requête) avant une reprise par la tâche de fond.</summary>
    public static readonly TimeSpan Grace = TimeSpan.FromMinutes(1);

    private OutboxMessage()
    {
    }

    public Guid Id { get; private set; }
    public string Type { get; private set; } = string.Empty;
    public string Payload { get; private set; } = string.Empty;
    public DateTimeOffset OccurredAt { get; private set; }
    public DateTimeOffset? ProcessedAt { get; private set; }
    public int Attempts { get; private set; }
    public DateTimeOffset? NextAttemptAt { get; private set; }
    public string? LastError { get; private set; }
    public List<string> HandledBy { get; private set; } = [];

    public static OutboxMessage Create(Type type, string payload, DateTimeOffset now) => new()
    {
        Id = Guid.CreateVersion7(now),
        Type = type.FullName!,
        Payload = payload,
        OccurredAt = now,
        NextAttemptAt = now + Grace
    };

    public void Handled(string handler)
    {
        if (!HandledBy.Contains(handler))
        {
            HandledBy.Add(handler);
        }
    }

    /// <summary>Aucune erreur : traité. Sinon nouvel essai après 1, 2, 4… minutes (1 h au plus).</summary>
    public void Complete(IReadOnlyCollection<string> errors, DateTimeOffset now)
    {
        if (errors.Count == 0)
        {
            ProcessedAt = now;
            NextAttemptAt = null;
            LastError = null;
            return;
        }

        Attempts++;
        var error = string.Join(" | ", errors);
        LastError = error.Length > 2000 ? error[..2000] : error;
        NextAttemptAt = now + TimeSpan.FromMinutes(Math.Min(60, Math.Pow(2, Attempts - 1)));
    }
}
