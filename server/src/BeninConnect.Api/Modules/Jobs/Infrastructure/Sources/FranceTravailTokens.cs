using System.Collections.Concurrent;
using System.Net;
using System.Net.Http.Headers;
using System.Runtime.CompilerServices;

namespace BeninConnect.Modules.Jobs.Infrastructure.Sources;

/// <summary>Jetons OAuth2 France Travail en cache (par identifiant client), renouvelés avant expiration.</summary>
public sealed class FranceTravailTokens
{
    public ConcurrentDictionary<string, (string Token, DateTimeOffset ExpiresAt)> Cache { get; } = new();
}
