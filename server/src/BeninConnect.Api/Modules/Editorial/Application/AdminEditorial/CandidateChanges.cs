using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Dtos;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial;

/// <summary>Modification d'un contenu par la console, avec journal d'audit.</summary>
public sealed class CandidateChanges(IEditorialDb db, IAdminSession admin, CandidateViews candidateViews)
{
    public async Task<CandidateDto> UpdateAsync(Guid id, Action<ContentCandidate> change, Func<ContentCandidate, string>? audit, CancellationToken ct)
    {
        var candidate = await db.Candidates.FirstOrDefaultAsync(c => c.Id == id, ct) ?? throw new NotFoundException("Contenu");
        var before = candidate.Status;
        change(candidate);
        await db.SaveChangesAsync(ct);
        if (audit is not null)
        {
            await admin.LogAsync($"Éditorial : {ContentCandidate.Label(before)} → {ContentCandidate.Label(candidate.Status)}", "Editorial", candidate.Id,
                $"{candidate.SourceTitle} — {audit(candidate)}", ct);
        }

        return (await candidateViews.DescribeAsync([candidate], ct))[0];
    }
}
