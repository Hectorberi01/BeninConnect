using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Search.Handlers;

public sealed class GetServiceCategoriesHandler(IServicesDb db, ServicesConfiguration servicesConfig, CategoryCounts categoryCounts) : IRequestHandler<GetServiceCategoriesQuery, IReadOnlyList<CategoryDto>>
{
    public async Task<IReadOnlyList<CategoryDto>> Handle(GetServiceCategoriesQuery request, CancellationToken ct)
    {
        await servicesConfig.EnsureCatalogAsync(ct);
        var categories = await db.Categories.AsNoTracking().Where(c => c.IsActive).OrderBy(c => c.SortOrder).ThenBy(c => c.Name).ToListAsync(ct);
        var counts = await categoryCounts.ActiveProvidersByCategoryAsync(ct);
        return ServiceCatalogQueries.Tree(categories, counts);
    }
}
