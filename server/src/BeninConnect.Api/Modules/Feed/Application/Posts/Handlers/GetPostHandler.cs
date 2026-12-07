using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class GetPostHandler(PostAccess access) : IRequestHandler<GetPostQuery, PostDto>
{
    public async Task<PostDto> Handle(GetPostQuery request, CancellationToken ct) =>
        (await access.GetVisibleAsync(request.Id, ct)).ToDto();
}
