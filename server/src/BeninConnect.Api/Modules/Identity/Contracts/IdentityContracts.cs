using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Contracts;

// Contrat public du module Identity : seule partie visible des autres modules.

public sealed record UserDto(
    Guid Id, string FirstName, string LastName, string Email, string Profession, string Country, string City,
    string OriginCity, string Bio, IReadOnlyList<string> Interests, string AvatarColor, string? CoverImage,
    DateTimeOffset JoinedAt, bool IsEmailVerified, string? AvatarImage, bool IsOfficial = false);

public sealed record MemberStats(int Total, int Verified, int Suspended, IReadOnlyList<DateTimeOffset> JoinedSince, IReadOnlyList<LabelCount> TopCountries);

public sealed record MemberExportRow(
    Guid Id, string FirstName, string LastName, string Email, string Country, string City, DateTimeOffset JoinedAt, bool IsEmailVerified, bool IsSuspended);

/// <summary>Annuaire des membres : existence, profils, noms.</summary>
public interface IMemberDirectory
{
    Task<bool> ExistsAsync(Guid userId, CancellationToken ct);

    Task<IReadOnlyDictionary<Guid, UserDto>> GetUsersAsync(IEnumerable<Guid> ids, CancellationToken ct);

    /// <summary>Prénom + nom ; les membres absents ne figurent pas dans le résultat.</summary>
    Task<IReadOnlyDictionary<Guid, string>> GetNamesAsync(IEnumerable<Guid> ids, CancellationToken ct);

    /// <summary>Membres vus par « viewerId » (null : visiteur anonyme) : email masqué, confidentialité appliquée.</summary>
    Task<IReadOnlyDictionary<Guid, UserDto>> GetUsersForViewerAsync(Guid? viewerId, IEnumerable<Guid> ids, CancellationToken ct);

    /// <summary>Membres actifs (email vérifié, non suspendus, hors compte officiel), par identifiant croissant après « after ».</summary>
    Task<IReadOnlyList<Guid>> GetActiveMemberIdsAsync(Guid? after, int take, CancellationToken ct);
}

/// <summary>Relations entre membres : blocages, messages acceptés.</summary>
public interface IMemberRelations
{
    /// <summary>Membres que userId a bloqués ou qui l'ont bloqué : contenus et messages masqués dans les deux sens.</summary>
    Task<IReadOnlySet<Guid>> GetBlockedRelationsAsync(Guid userId, CancellationToken ct);

    /// <summary>Réglage « Autoriser les messages » : false, aucune nouvelle discussion.</summary>
    Task<bool> AcceptsNewMessagesAsync(Guid userId, CancellationToken ct);
}

/// <summary>Compte officiel BéninConnect (publications éditoriales, support).</summary>
public interface IOfficialAccount
{
    /// <summary>Compte officiel existant (le plus ancien), sinon créé avec les valeurs par défaut. Sert aussi au support.</summary>
    Task<Guid> GetOfficialAccountAsync(CancellationToken ct);

    /// <summary>Compte officiel (publications éditoriales) : créé s'il n'existe pas, renvoie son identifiant.</summary>
    Task<Guid> EnsureOfficialAccountAsync(string name, string email, string bio, CancellationToken ct);
}

/// <summary>Console : suspension, statistiques, export des membres.</summary>
public interface IMemberAdministration
{
    /// <summary>Suspension décidée par la modération ; retourne le nom du membre.</summary>
    Task<string> SuspendAsync(Guid userId, string reason, CancellationToken ct);

    Task<MemberStats> GetStatsAsync(DateTimeOffset since, CancellationToken ct);

    Task<IReadOnlyList<DateTimeOffset>> GetJoinDatesAsync(DateTimeOffset since, CancellationToken ct);

    Task<IReadOnlyList<MemberExportRow>> GetExportRowsAsync(CancellationToken ct);
}

/// <summary>Emails envoyés aux membres par les autres modules.</summary>
public interface IMemberEmails
{
    /// <summary>Email en texte brut à un membre vérifié et non suspendu ; false sinon (aucun envoi).</summary>
    Task<bool> SendEmailAsync(Guid userId, string subject, string textBody, CancellationToken ct);
}

/// <summary>Email vérifié pour la première fois (message de bienvenue).</summary>
public sealed record MemberVerified(Guid UserId) : IIntegrationEvent;

/// <summary>Compte supprimé par son titulaire : chaque module efface les données du membre.</summary>
public sealed record MemberDeleted(Guid UserId) : IIntegrationEvent;

/// <summary>Clés des tâches de fond du module (planifiées par BackgroundJobs).</summary>
public static class IdentityTasks
{
    public const string AccountsCleanup = "identity.accounts-cleanup";
    public const string OrphanMemberData = "identity.orphan-member-data";
}

public sealed record PrivacySettingsDto(bool PrivateProfile, bool ShowCity, bool AllowMessages);

/// <summary>
/// Contacts d'un membre pour le profil privé, fournis par les modules qui les connaissent
/// (communautés en commun, discussions). Renvoie ceux de « userIds » qui sont des contacts de « viewerId ».
/// </summary>
public interface IContactDirectory
{
    Task<IReadOnlySet<Guid>> ContactsAmongAsync(Guid viewerId, IReadOnlyCollection<Guid> userIds, CancellationToken ct);
}
