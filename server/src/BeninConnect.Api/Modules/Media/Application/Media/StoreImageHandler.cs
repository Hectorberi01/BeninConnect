using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Media.Application;

public sealed class StoreImageHandler(ImageUploads uploads) : IRequestHandler<StoreImageCommand, MediaResponse>
{
    public async Task<MediaResponse> Handle(StoreImageCommand request, CancellationToken ct) =>
        new(await uploads.SaveAsync(request.Content, request.Length, ct));
}
