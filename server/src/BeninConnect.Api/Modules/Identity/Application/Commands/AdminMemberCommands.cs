using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Commands;

public sealed record SuspendMemberCommand(Guid Id, string Reason) : ICommand<AdminMemberDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Reason), Reason, "Le motif", 5, 300);
}

public sealed record ReactivateMemberCommand(Guid Id) : ICommand<AdminMemberDto>;
