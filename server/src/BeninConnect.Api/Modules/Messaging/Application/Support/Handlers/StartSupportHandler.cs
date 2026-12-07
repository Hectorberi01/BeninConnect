using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Support.Handlers;

public sealed class StartSupportHandler(IMessagingDb db, IMemberDirectory memberDirectory, IOfficialAccount officialAccount, TimeProvider clock, SupportThreadReader threads, OfficialMessages officialMessages) : IRequestHandler<StartSupportCommand, SupportThreadDto>
{
    public async Task<SupportThreadDto> Handle(StartSupportCommand request, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var member = (await memberDirectory.GetUsersAsync([request.UserId], ct)).GetValueOrDefault(request.UserId);
        if (member is null || member.IsOfficial)
        {
            throw new NotFoundException("Membre");
        }

        var conversation = await db.Conversations.Include(c => c.Participants)
            .FirstOrDefaultAsync(c => c.Participants.Count == 2 && c.Participants.Any(p => p.UserId == member.Id) && c.Participants.Any(p => p.UserId == official), ct);
        if (conversation is null)
        {
            conversation = Conversation.CreateDirect(Guid.NewGuid(), official, member.Id, clock.GetUtcNow());
            db.Conversations.Add(conversation);
        }

        await officialMessages.PostAsOfficialAsync(conversation, official, request.Content, "Message du compte officiel", ct);
        return await threads.ReadAsync(conversation.Id, ct);
    }
}
