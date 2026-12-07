using BeninConnect.Modules.Identity.Application;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Identity.Infrastructure.Tasks;

/// <summary>
/// Comptes : codes de réinitialisation expirés effacés, comptes jamais vérifiés supprimés après UnverifiedAccountDays
/// (même chemin que la suppression par le membre : MemberDeleted).
/// </summary>
public sealed class AccountsCleanupTask(IIdentityDb db, AccountCleanupSettings settings, TimeProvider clock, AccountRemoval accountRemoval) : IScheduledTask
{
    private const int Batch = 100;

    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var codes = await db.Users.Where(u => u.PasswordResetExpiresAt != null && u.PasswordResetExpiresAt < now)
            .ExecuteUpdateAsync(s => s
                .SetProperty(u => u.PasswordResetCode, (string?)null)
                .SetProperty(u => u.PasswordResetExpiresAt, (DateTimeOffset?)null)
                .SetProperty(u => u.PasswordResetAttempts, 0), ct);

        var removed = 0;
        if (settings.UnverifiedAccountDays > 0)
        {
            var limit = now.AddDays(-settings.UnverifiedAccountDays);
            var stale = await db.Users.Where(u => !u.IsEmailVerified && u.JoinedAt < limit).OrderBy(u => u.JoinedAt).Take(Batch).ToListAsync(ct);
            foreach (var user in stale)
            {
                await accountRemoval.RemoveAsync(user, ct);
                removed++;
            }
        }

        return $"{codes} code(s) de réinitialisation expiré(s) effacé(s), {removed} compte(s) non vérifié(s) supprimé(s).";
    }
}
