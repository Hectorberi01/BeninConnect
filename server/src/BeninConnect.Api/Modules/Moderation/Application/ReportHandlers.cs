using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Moderation.Application.Commands;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Application.Targets;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Moderation.Application;

public sealed class ReportHandlers(IModerationDb db, ReportTargets targets, ICurrentUser me, TimeProvider clock)
    : IRequestHandler<CreateReportCommand, ReportCreatedDto>
{
    public async Task<ReportCreatedDto> Handle(CreateReportCommand request, CancellationToken ct)
    {
        var ownerId = await targets.For(request.TargetType).OwnerAsync(request.TargetId, ct);
        if (ownerId is null)
        {
            throw new NotFoundException("Contenu");
        }

        if (await db.Reports.AnyAsync(r => r.ReporterId == me.Id && r.TargetType == request.TargetType && r.TargetId == request.TargetId
                                           && r.Status == ReportStatus.Open, ct))
        {
            throw new ConflictException("Vous avez déjà signalé ce contenu ; il est en cours d'examen.");
        }

        var report = Report.Create(Guid.NewGuid(), me.Id, request.TargetType, request.TargetId, ownerId.Value, request.Reason, request.Details, clock.GetUtcNow());
        db.Reports.Add(report);
        await db.SaveChangesAsync(ct);
        return new ReportCreatedDto(report.Id);
    }
}
