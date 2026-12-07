using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Application.Support;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class StartDirectConversationHandler(IMessagingDb db, IMemberDirectory memberDirectory, IMemberRelations memberRelations, ICurrentUser me, TimeProvider clock, OfficialConversations official, BlockCheck blockCheck) : IRequestHandler<StartDirectConversationCommand, ConversationDto>
{
    public async Task<ConversationDto> Handle(StartDirectConversationCommand request, CancellationToken ct)
    {
        var other = (await memberDirectory.GetUsersAsync([request.OtherUserId], ct)).GetValueOrDefault(request.OtherUserId)
                    ?? throw new NotFoundException("Membre");
        if (other.IsOfficial)
        {
            return await official.OpenAsync(me.Id, ct); // écrire au compte officiel = support
        }

        await blockCheck.EnsureNotBlockedAsync([request.OtherUserId], ct);

        var existing = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Count == 2
                        && c.Participants.Any(p => p.UserId == me.Id)
                        && c.Participants.Any(p => p.UserId == request.OtherUserId))
            .FirstOrDefaultAsync(ct);

        if (existing is not null)
        {
            return existing.ToDto();
        }

        if (!await memberRelations.AcceptsNewMessagesAsync(request.OtherUserId, ct))
        {
            throw new DomainException($"{other.FirstName} n'accepte pas de nouveaux messages.");
        }

        var conversation = Conversation.CreateDirect(Guid.NewGuid(), me.Id, request.OtherUserId, clock.GetUtcNow());
        db.Conversations.Add(conversation);
        await db.SaveChangesAsync(ct);
        return conversation.ToDto();
    }
}
