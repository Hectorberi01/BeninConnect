using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminAuth;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Domain.AdminUsers;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Commands;

public sealed record CreateAdminCommand(string Email, string DisplayName, AdminRole Role, string Password) : ICommand<AdminAccountDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Email(nameof(Email), Email)
            .Concat(Rules.Length(nameof(DisplayName), DisplayName, "Le nom", 2, 80))
            .Concat(AdminRules.Password(nameof(Password), Password));
}

public sealed record UpdateAdminCommand(Guid Id, string DisplayName, AdminRole Role, bool IsActive) : ICommand<AdminAccountDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(DisplayName), DisplayName, "Le nom", 2, 80);
}

public sealed record ResetAdminPasswordCommand(Guid Id, string Password) : ICommand<AdminAccountDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => AdminRules.Password(nameof(Password), Password);
}
