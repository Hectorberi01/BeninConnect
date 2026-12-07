namespace BeninConnect.Shared.Application;

/// <summary>Membres encore présents dans les données d'un module : mêmes colonnes que celles effacées par son abonné à MemberDeleted.</summary>
public interface IMemberReferences
{
    Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct);
}
