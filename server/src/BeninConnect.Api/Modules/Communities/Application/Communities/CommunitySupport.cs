using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Domain.Communities;

namespace BeninConnect.Modules.Communities.Application.Communities;

/// <summary>Outils partagés par les handlers des communautés.</summary>
public sealed class CommunitySupport(ICommunitiesDb db)
{
    public IQueryable<Community> Read => db.Communities.AsNoTracking().Include(c => c.Members);

    public async Task<Community> LoadAsync(Guid id, CancellationToken ct) =>
        await db.Communities.Include(c => c.Members).Include(c => c.JoinRequests).FirstOrDefaultAsync(c => c.Id == id, ct)
        ?? throw new NotFoundException("Communauté");
}
