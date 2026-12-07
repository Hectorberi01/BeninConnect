namespace BeninConnect.Modules.Identity.Contracts;

/// <summary>
/// Contacts d'un membre pour le profil privé, fournis par les modules qui les connaissent
/// (communautés en commun, discussions). Renvoie ceux de « userIds » qui sont des contacts de « viewerId ».
/// </summary>
public interface IContactDirectory
{
    Task<IReadOnlySet<Guid>> ContactsAmongAsync(Guid viewerId, IReadOnlyCollection<Guid> userIds, CancellationToken ct);
}
