using BeninConnect.Modules.Communities.Contracts.Dtos;

namespace BeninConnect.Modules.Communities.Contracts;

/// <summary>Communautés vues par les autres modules : informations, adhésions.</summary>
public interface ICommunityDirectory
{
    Task<IReadOnlyDictionary<Guid, CommunityInfo>> GetInfosAsync(IEnumerable<Guid> ids, CancellationToken ct);

    Task<bool> IsMemberAsync(Guid communityId, Guid userId, CancellationToken ct);

    Task<IReadOnlyList<Guid>> GetCommunityIdsOfMemberAsync(Guid userId, CancellationToken ct);

    Task<IReadOnlyList<string>> GetCommunityNamesOfMemberAsync(Guid userId, CancellationToken ct);

    /// <summary>Communautés d'un membre avec son rôle, de la plus récente à la plus ancienne.</summary>
    Task<IReadOnlyList<MemberCommunity>> GetMembershipsAsync(Guid userId, CancellationToken ct);
}
