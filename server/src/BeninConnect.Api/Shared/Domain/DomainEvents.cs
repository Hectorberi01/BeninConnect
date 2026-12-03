namespace BeninConnect.Shared.Domain;

/// <summary>Fait métier levé par un agrégat. Traité au moment de SaveChangesAsync, dans la même transaction.</summary>
public interface IDomainEvent;

/// <summary>Agrégat qui lève des événements de domaine ; ils sont retirés une fois traités.</summary>
public interface IRaisesDomainEvents
{
    bool HasDomainEvents();

    IReadOnlyList<IDomainEvent> PullDomainEvents();
}

/// <summary>Liste d'événements à placer dans un champ privé de l'agrégat (jamais une propriété : EF la mapperait).</summary>
public sealed class DomainEventList
{
    private readonly List<IDomainEvent> _events = [];

    public void Raise(IDomainEvent domainEvent) => _events.Add(domainEvent);

    public bool Any() => _events.Count > 0;

    public IReadOnlyList<IDomainEvent> Pull()
    {
        var events = _events.ToList();
        _events.Clear();
        return events;
    }
}
