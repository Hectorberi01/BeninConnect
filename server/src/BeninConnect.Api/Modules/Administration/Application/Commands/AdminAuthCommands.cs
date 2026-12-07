using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed record AdminLoginCommand(string Email, string Password) : ICommand<AdminAuthResponse>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Email(nameof(Email), Email).Concat(Rules.Required(nameof(Password), Password, "Le mot de passe"));
}

public sealed record ChangeAdminPasswordCommand(string CurrentPassword, string NewPassword) : ICommand<AdminMeDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => AdminRules.Password(nameof(NewPassword), NewPassword);
}
