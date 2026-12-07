using System.Collections.Concurrent;
using System.Reflection;
using Microsoft.Extensions.DependencyInjection;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Shared.Application.Mediator;

/// <summary>Dispatcher minimal (sans dépendance externe) : validation, handler résolu par DI, lot d'événements.</summary>
public sealed class Sender(IServiceProvider services) : ISender
{
    private static readonly ConcurrentDictionary<(Type, Type), (Type HandlerType, MethodInfo Handle)> Cache = new();

    public async Task<TResult> Send<TResult>(IRequest<TResult> request, CancellationToken cancellationToken = default)
    {
        if (request is IValidatable validatable)
        {
            var errors = validatable.Validate()
                .GroupBy(e => e.Field)
                .ToDictionary(g => g.Key, g => g.Select(e => e.Error).ToArray());

            if (errors.Count > 0)
            {
                throw new ValidationException(errors);
            }
        }

        var (handlerType, handle) = Cache.GetOrAdd((request.GetType(), typeof(TResult)), static key =>
        {
            var type = typeof(IRequestHandler<,>).MakeGenericType(key.Item1, key.Item2);
            return (type, type.GetMethod("Handle")!);
        });

        var handler = services.GetRequiredService(handlerType);
        var batch = services.GetService<IEventBatch>();
        var owner = batch?.Open() == true;
        try
        {
            var result = await (Task<TResult>)handle.Invoke(handler, [request, cancellationToken])!;
            if (owner)
            {
                await batch!.CompleteAsync(cancellationToken);
            }

            return result;
        }
        catch (TargetInvocationException ex) when (ex.InnerException is not null)
        {
            if (owner)
            {
                await batch!.AbandonAsync(CancellationToken.None);
            }

            System.Runtime.ExceptionServices.ExceptionDispatchInfo.Throw(ex.InnerException);
            throw;
        }
        catch when (owner)
        {
            await batch!.AbandonAsync(CancellationToken.None);
            throw;
        }
    }
}
