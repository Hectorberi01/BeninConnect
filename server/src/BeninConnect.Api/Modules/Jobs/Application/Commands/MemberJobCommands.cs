using System.Text;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed record SetJobFavoriteCommand(Guid Id, bool Favorite) : ICommand<FavoriteDto>;

public sealed record ReportJobOfferCommand(Guid Id, string Reason) : ICommand<CountDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Reason), Reason, "Le motif", 3, 500);
}
