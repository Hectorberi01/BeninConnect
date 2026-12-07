using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Privacy;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Users;

public sealed class SearchUsersHandler(IIdentityDb db, ICurrentUser me, UserViews views) : IRequestHandler<SearchUsersQuery, IReadOnlyList<UserDto>>
{
    public async Task<IReadOnlyList<UserDto>> Handle(SearchUsersQuery request, CancellationToken ct)
    {
        var query = db.Users.AsNoTracking().Where(u => u.IsEmailVerified);
        if (!string.IsNullOrWhiteSpace(request.Search))
        {
            var q = request.Search.Trim().ToLower();
            // Ville et profession masquées : pas de recherche dessus
            query = query.Where(u =>
                (u.FirstName + " " + u.LastName).ToLower().Contains(q)
                || (u.ShowCity && !u.PrivateProfile && u.City.ToLower().Contains(q))
                || u.Country.ToLower().Contains(q)
                || (!u.PrivateProfile && u.Profession.ToLower().Contains(q)));
        }

        return await views.ForAsync(me.Id, await query.OrderBy(u => u.FirstName).Take(100).ToListAsync(ct), ct);
    }
}
