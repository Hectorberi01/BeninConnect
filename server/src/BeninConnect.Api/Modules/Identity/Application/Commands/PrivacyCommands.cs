using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

public sealed record UpdatePrivacyCommand(bool PrivateProfile, bool ShowCity, bool AllowMessages) : ICommand<PrivacySettingsDto>;
