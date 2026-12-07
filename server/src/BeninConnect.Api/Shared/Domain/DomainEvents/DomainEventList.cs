namespace BeninConnect.Shared.Domain.DomainEvents;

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
