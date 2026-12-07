using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Application.Search;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminCatalog;

// Console des services : catégories et réglages.
public sealed class GetAdminCategoriesHandler(IServicesDb db, ServicesConfiguration servicesConfig, CategoryCounts categoryCounts) : IRequestHandler<GetAdminCategoriesQuery, IReadOnlyList<CategoryDto>>
{
    public async Task<IReadOnlyList<CategoryDto>> Handle(GetAdminCategoriesQuery request, CancellationToken ct)
    {
        await servicesConfig.EnsureCatalogAsync(ct);
        var categories = await db.Categories.AsNoTracking().OrderBy(c => c.SortOrder).ThenBy(c => c.Name).ToListAsync(ct);
        return ServiceCatalogQueries.Tree(categories, await categoryCounts.ActiveProvidersByCategoryAsync(ct));
    }
}
