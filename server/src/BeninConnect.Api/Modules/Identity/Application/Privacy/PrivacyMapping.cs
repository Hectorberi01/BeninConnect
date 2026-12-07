using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Modules.Identity.Contracts.Dtos;

namespace BeninConnect.Modules.Identity.Application.Privacy;

public static class PrivacyMapping
{
    public static PrivacySettingsDto Privacy(this User u) => new(u.PrivateProfile, u.ShowCity, u.AllowMessages);
}
