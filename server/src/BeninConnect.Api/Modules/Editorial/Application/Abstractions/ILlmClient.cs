using System.Net;

namespace BeninConnect.Modules.Editorial.Application.Abstractions;

/// <summary>Fournisseur de rédaction (Claude). Non configuré : les articles attendent une rédaction dans la console.</summary>
public interface ILlmClient
{
    bool IsConfigured { get; }

    string Model { get; }

    Task<string> CompleteAsync(string system, string user, CancellationToken ct);
}
