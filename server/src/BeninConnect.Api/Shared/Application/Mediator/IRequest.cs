using System.Reflection;

namespace BeninConnect.Shared.Application.Mediator;

/// <summary>Requête CQRS : une commande modifie l'état, une requête le lit.</summary>
public interface IRequest<TResult>;
