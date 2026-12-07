using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Search;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.Admin.AdminCatalog;

public sealed class SaveCategoryHandler(IServicesDb db, IAdminSession admin, ServicesConfiguration servicesConfig, CategoryCounts categoryCounts) : IRequestHandler<SaveCategoryCommand, CategoryDto>
{
    public async Task<CategoryDto> Handle(SaveCategoryCommand request, CancellationToken ct)
    {
        await servicesConfig.EnsureCatalogAsync(ct);
        ServiceCategory? parent = null;
        if (request.ParentId is { } parentId)
        {
            parent = await db.Categories.AsNoTracking().FirstOrDefaultAsync(c => c.Id == parentId, ct) ?? throw new NotFoundException("Catégorie parente");
            if (parent.ParentId is not null)
            {
                throw new DomainException("Deux niveaux au plus : choisissez une catégorie principale comme parente.");
            }
        }

        var slug = (request.Slug ?? string.Empty).Trim().ToLowerInvariant();
        if (await db.Categories.AnyAsync(c => c.Slug == slug && c.Id != request.Id, ct))
        {
            throw new DomainException("Cet identifiant est déjà utilisé.");
        }

        ServiceCategory category;
        if (request.Id is { } id)
        {
            category = await db.Categories.FirstOrDefaultAsync(c => c.Id == id, ct) ?? throw new NotFoundException("Catégorie");
            if (request.ParentId is not null && await db.Categories.AnyAsync(c => c.ParentId == id, ct))
            {
                throw new DomainException("Cette catégorie a des sous-catégories : elle doit rester une catégorie principale.");
            }

            category.Update(slug, request.Name, request.Icon, request.ParentId, request.SortOrder, request.IsActive, request.RequiresQualification);
        }
        else
        {
            category = ServiceCategory.Create(slug, request.Name, request.Icon, request.ParentId, request.SortOrder, request.RequiresQualification);
            if (!request.IsActive)
            {
                category.Update(slug, request.Name, request.Icon, request.ParentId, request.SortOrder, false, request.RequiresQualification);
            }

            db.Categories.Add(category);
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync(request.Id is null ? "Catégorie de service créée" : "Catégorie de service modifiée", "ServiceCategory", category.Id,
            $"{category.Name}{(category.IsActive ? "" : " (désactivée)")}{(category.RequiresQualification ? " — métier réglementé" : "")}", ct);
        var counts = await categoryCounts.ActiveProvidersByCategoryAsync(ct);
        return new CategoryDto(category.Id, category.Slug, category.Name, category.Icon, category.ParentId, category.SortOrder, category.IsActive,
            category.RequiresQualification, counts.GetValueOrDefault(category.Id), []);
    }
}
