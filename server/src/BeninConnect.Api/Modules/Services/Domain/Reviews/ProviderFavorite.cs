namespace BeninConnect.Modules.Services.Domain.Reviews;

public sealed class ProviderFavorite
{
    public Guid UserId { get; private set; }
    public Guid ProviderId { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    private ProviderFavorite() { }
    public static ProviderFavorite Create(
        Guid userId, Guid providerId, DateTimeOffset now) => new()
    {
        UserId = userId, 
        ProviderId = providerId, 
        CreatedAt = now
    };
}
