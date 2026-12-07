using BeninConnect.Modules.Voyages.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Api;

/// <summary>Module masqué par l'équipe : les routes membres répondent 404.</summary>
public sealed class VoyagesEnabledFilter : IEndpointFilter
{
    public async ValueTask<object?> InvokeAsync(EndpointFilterInvocationContext context, EndpointFilterDelegate next)
    {
        var http = context.HttpContext;
        var status = await http.RequestServices.GetRequiredService<ISender>().Send(new GetVoyagesStatusQuery(), http.RequestAborted);
        if (!status.Enabled)
        {
            return Results.Problem(statusCode: StatusCodes.Status404NotFound, title: "Service indisponible",
                detail: "Le service Voyages n'est pas encore disponible.");
        }

        return await next(context);
    }
}
