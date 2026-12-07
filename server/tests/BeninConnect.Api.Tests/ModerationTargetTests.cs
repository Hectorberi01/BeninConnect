using BeninConnect.Modules.Moderation.Application;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using Microsoft.Extensions.DependencyInjection;
using BeninConnect.Modules.Moderation.Application.Targets;
using BeninConnect.Modules.Moderation.Domain.Reports;

namespace BeninConnect.Api.Tests;

/// <summary>Cibles de signalement : enums alignés, une stratégie par cible, capacités attendues (masquer, supprimer, suspendre).</summary>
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

    [Theory]
    [InlineData(ReportTargetType.Post, true, true, true)]
    [InlineData(ReportTargetType.Comment, false, true, true)]
    [InlineData(ReportTargetType.User, false, false, true)]
    [InlineData(ReportTargetType.Community, false, true, false)]
    public void Each_target_has_the_expected_capabilities(ReportTargetType type, bool hideable, bool deletable, bool suspendable)
    {
        using var scope = factory.Services.CreateScope();
        var target = scope.ServiceProvider.GetRequiredService<ReportTargets>().For(type);
        Assert.Equal(hideable, target is IHideableTarget);
        Assert.Equal(deletable, target is IDeletableTarget);
        Assert.Equal(suspendable, target is ISuspendableTarget);
    }
}
