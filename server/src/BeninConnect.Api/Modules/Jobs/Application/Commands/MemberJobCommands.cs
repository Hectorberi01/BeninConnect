using System.Text;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.Commands;

public sealed record SetJobFavoriteCommand(Guid Id, bool Favorite) : ICommand<FavoriteDto>;

public sealed record ReportJobOfferCommand(Guid Id, string Reason) : ICommand<CountDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Reason), Reason, "Le motif", 3, 500);
}
