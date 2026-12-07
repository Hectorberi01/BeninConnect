using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

/// <summary>Suppression définitive du compte connecté, confirmée par le mot de passe.</summary>
public sealed record DeleteAccountCommand(string Password) : ICommand<bool>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Required(nameof(Password), Password, "Le mot de passe");
}
