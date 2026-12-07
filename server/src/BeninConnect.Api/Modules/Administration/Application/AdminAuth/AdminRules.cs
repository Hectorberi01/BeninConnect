using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Domain.AdminUsers;

namespace BeninConnect.Modules.Administration.Application.AdminAuth;

internal static class AdminRules
{
    // Comptes à privilèges : 10 caractères minimum, avec lettres et chiffres.
    public static IEnumerable<(string, string)> Password(string field, string? value)
    {
        if (string.IsNullOrEmpty(value) || value.Length < 10 || !value.Any(char.IsLetter) || !value.Any(char.IsDigit))
        {
            yield return (field, "Le mot de passe doit contenir au moins 10 caractères, dont des lettres et des chiffres.");
        }
    }

    public static AdminMeDto ToMe(this AdminUser a) => new(a.Id, a.Email, a.DisplayName, a.Role, RolePermissions.For(a.Role));
}
