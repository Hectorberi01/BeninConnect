using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminAuth;

public sealed class GetAdminMeHandler(AdminSession admin) : IRequestHandler<GetAdminMeQuery, AdminMeDto>
{
    public async Task<AdminMeDto> Handle(GetAdminMeQuery request, CancellationToken ct) => (await admin.GetAccountAsync(ct)).ToMe();
}
