using System.Security.Cryptography;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Commands;

public sealed record LoginCommand(string Email, string Password) : ICommand<AuthResponse>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Email(nameof(Email), Email).Concat(Rules.Required(nameof(Password), Password, "Le mot de passe"));
}

public sealed record RegisterCommand(string FirstName, string LastName, string Email, string Country, string City, string Password)
    : ICommand<UserDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Length(nameof(FirstName), FirstName, "Le prénom", 2, 40)
            .Concat(Rules.Length(nameof(LastName), LastName, "Le nom", 2, 40))
            .Concat(Rules.Email(nameof(Email), Email))
            .Concat(Rules.Required(nameof(Country), Country, "Le pays"))
            .Concat(Rules.Required(nameof(City), City, "La ville"))
            .Concat(Rules.Password(nameof(Password), Password));
}

public sealed record VerifyEmailCommand(string Email, string Code) : ICommand<AuthResponse>, IValidatable
{
    public IEnumerable<(string, string)> Validate()
    {
        if (Code?.Trim() is not { Length: 6 } c || !c.All(char.IsDigit))
        {
            yield return (nameof(Code), "Le code contient 6 chiffres.");
        }
    }
}

/// <summary>Renvoi du code / mot de passe oublié : réponse identique que le compte existe ou non.</summary>
public sealed record ResendVerificationCodeCommand(string Email) : ICommand<bool>;

public sealed record ForgotPasswordCommand(string Email) : ICommand<bool>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Email(nameof(Email), Email);
}

public sealed record ResetPasswordCommand(string Email, string Code, string NewPassword) : ICommand<bool>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Email(nameof(Email), Email).Concat(Rules.Password(nameof(NewPassword), NewPassword));
}
