using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;

namespace BeninConnect.Modules.Identity.Application;

public static class PrivacyMapping
{
    public static PrivacySettingsDto Privacy(this User u) => new(u.PrivateProfile, u.ShowCity, u.AllowMessages);
}
