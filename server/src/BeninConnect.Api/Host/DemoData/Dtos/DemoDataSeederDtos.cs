using System.Globalization;
using System.Text;

namespace BeninConnect.Host.DemoData.Dtos;

/// <summary>
/// Compte principal du jeu de démonstration (index 0) ; mot de passe commun à tous les membres de démo.
/// Environnement de revue : compte donné à Apple / Google, sans comptes de console.
/// </summary>
public sealed record DemoSeedAccount(string Email, string Password, bool SeedAdmins)
{
    public static DemoSeedAccount Default { get; } = new(DemoDataSeeder.DemoEmail, DemoDataSeeder.DemoPassword, true);
}
