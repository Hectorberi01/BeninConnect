using System.Reflection;

namespace BeninConnect.Shared.Application;

public interface ICommand<TResult> : IRequest<TResult>;
