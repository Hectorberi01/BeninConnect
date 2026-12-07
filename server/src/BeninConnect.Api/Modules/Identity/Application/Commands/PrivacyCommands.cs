using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Commands;

public sealed record UpdatePrivacyCommand(bool PrivateProfile, bool ShowCity, bool AllowMessages) : ICommand<PrivacySettingsDto>;
