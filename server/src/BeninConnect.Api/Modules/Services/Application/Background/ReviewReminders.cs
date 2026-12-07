using BeninConnect.Modules.Services.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Domain.Enums;

namespace BeninConnect.Modules.Services.Application.Background;

/// <summary>Rappel d'avis au client, une fois, quelques heures après une prestation terminée.</summary>
public sealed class ReviewReminders(IServicesDb db, ServicesOptions options, TimeProvider clock)
{
    public async Task<int> SendAsync(CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var due = now.AddHours(-options.ReviewReminderHours);
        var reviewed = db.Reviews.Select(r => r.RequestId);
        var requests = await db.Requests
            .Where(r => r.Status == RequestStatus.Completed && r.CompletedAt <= due && r.ReviewReminderSentAt == null && !reviewed.Contains(r.Id))
            .Take(200).ToListAsync(ct);
        foreach (var request in requests)
        {
            request.MarkReminded(now); // ReviewReminderDue : le client est prévenu
        }

        await db.SaveChangesAsync(ct);

        return requests.Count;
    }
}
