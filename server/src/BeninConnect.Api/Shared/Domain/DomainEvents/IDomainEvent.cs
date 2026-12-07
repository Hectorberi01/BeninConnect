namespace BeninConnect.Shared.Domain.DomainEvents;

/// <summary>Fait métier levé par un agrégat. Traité au moment de SaveChangesAsync, dans la même transaction.</summary>
public interface IDomainEvent;
