using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed class GetAdminMeHandler(AdminSession admin) : IRequestHandler<GetAdminMeQuery, AdminMeDto>
{
    public async Task<AdminMeDto> Handle(GetAdminMeQuery request, CancellationToken ct) => (await admin.GetAccountAsync(ct)).ToMe();
}
