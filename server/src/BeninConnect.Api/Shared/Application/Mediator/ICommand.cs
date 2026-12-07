using System.Reflection;

namespace BeninConnect.Shared.Application.Mediator;

public interface ICommand<TResult> : IRequest<TResult>;
