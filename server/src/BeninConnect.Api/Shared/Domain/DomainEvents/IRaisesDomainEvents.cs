namespace BeninConnect.Shared.Domain;

/// <summary>Agrégat qui lève des événements de domaine ; ils sont retirés une fois traités.</summary>
public interface IRaisesDomainEvents
{
    bool HasDomainEvents();

    IReadOnlyList<IDomainEvent> PullDomainEvents();
}
