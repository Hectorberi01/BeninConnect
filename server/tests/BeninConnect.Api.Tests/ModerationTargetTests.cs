using BeninConnect.Modules.Moderation.Application;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using Microsoft.Extensions.DependencyInjection;

namespace BeninConnect.Api.Tests;

/// <summary>Cibles de signalement : l'enum du contrat et celui du domaine restent alignés, et chaque cible a sa stratégie.</summary>
[Collection(ApiCollection.Name)]
public sealed class ModerationTargetTests(ApiFactory factory)
{
    [Fact]
    public void Contract_and_domain_targets_have_the_same_names()
    {
        Assert.Equal(Enum.GetNames<ReportTarget>().Order(), Enum.GetNames<ReportTargetType>().Order());
    }

    [Fact]
    public void Each_target_type_has_exactly_one_strategy()
    {
        using var scope = factory.Services.CreateScope();
        var types = scope.ServiceProvider.GetServices<IReportTarget>().Select(t => t.Type).Order();
        Assert.Equal(Enum.GetValues<ReportTargetType>().Order(), types);
    }
}
