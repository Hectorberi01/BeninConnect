using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Api.Tests;

/// <summary>Agrégat Report : règles du signalement, sans base de données.</summary>
public sealed class ReportDomainTests
{
    private static readonly DateTimeOffset Now = new(2026, 12, 3, 12, 0, 0, TimeSpan.Zero);
    private static readonly Guid Reporter = Guid.NewGuid();

    private static Report NewReport(string? details = null) =>
        Report.Create(Guid.NewGuid(), Reporter, ReportTargetType.Post, Guid.NewGuid(), Guid.NewGuid(), ReportReason.Spam, details, Now);

    [Fact]
    public void A_member_cannot_report_their_own_content()
    {
        var error = Assert.Throws<DomainException>(() =>
            Report.Create(Guid.NewGuid(), Reporter, ReportTargetType.Post, Guid.NewGuid(), Reporter, ReportReason.Spam, null, Now));
        Assert.Equal("Vous ne pouvez pas signaler votre propre contenu.", error.Message);
    }

    [Fact]
    public void Details_are_trimmed_and_limited()
    {
        Assert.Equal("Lien suspect", NewReport("  Lien suspect  ").Details);
        Assert.Throws<DomainException>(() => NewReport(new string('x', Report.MaxDetails + 1)));
    }

    [Theory]
    [InlineData(ReportDecision.Dismiss, ReportStatus.Dismissed)]
    [InlineData(ReportDecision.Hide, ReportStatus.Resolved)]
    [InlineData(ReportDecision.Delete, ReportStatus.Resolved)]
    [InlineData(ReportDecision.Suspend, ReportStatus.Resolved)]
    public void The_decision_sets_the_status(ReportDecision decision, ReportStatus expected)
    {
        var report = NewReport();
        var admin = Guid.NewGuid();
        report.Resolve(decision, admin, "  Décision  ", Now.AddHours(1));

        Assert.Equal(expected, report.Status);
        Assert.Equal("Décision", report.Resolution);
        Assert.Equal(admin, report.ClosedByAdminId);
        Assert.Equal(Now.AddHours(1), report.ClosedAt);
    }

    [Fact]
    public void A_report_is_resolved_only_once()
    {
        var report = NewReport();
        report.EnsureOpen();
        report.Resolve(ReportDecision.Dismiss, Guid.NewGuid(), "Classé sans suite", Now);

        Assert.Throws<DomainException>(report.EnsureOpen);
        Assert.Throws<DomainException>(() => report.Resolve(ReportDecision.Hide, Guid.NewGuid(), "Publication masquée", Now));
    }

    [Fact]
    public void The_resolution_is_cut_to_its_column_size()
    {
        var report = NewReport();
        report.Resolve(ReportDecision.Hide, Guid.NewGuid(), new string('a', Report.MaxResolution + 50), Now);
        Assert.Equal(Report.MaxResolution, report.Resolution.Length);
    }
}
