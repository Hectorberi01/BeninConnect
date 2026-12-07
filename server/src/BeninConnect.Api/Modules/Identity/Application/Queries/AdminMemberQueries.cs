using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Queries;

/// <summary>Status : all, active, suspended, unverified.</summary>
public sealed record GetAdminMembersQuery(string? Search, string? Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminMemberDto>>;

public sealed record GetAdminMemberQuery(Guid Id) : IQuery<AdminMemberDetailDto>;
