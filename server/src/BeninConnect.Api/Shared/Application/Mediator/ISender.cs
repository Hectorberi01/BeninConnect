using System.Reflection;

namespace BeninConnect.Shared.Application;

public interface ISender
{
    Task<TResult> Send<TResult>(IRequest<TResult> request, CancellationToken cancellationToken = default);
}
