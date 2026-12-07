using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

public sealed class GetPostHandler(PostAccess access) : IRequestHandler<GetPostQuery, PostDto>
{
    public async Task<PostDto> Handle(GetPostQuery request, CancellationToken ct) =>
        (await access.GetVisibleAsync(request.Id, ct)).ToDto();
}
