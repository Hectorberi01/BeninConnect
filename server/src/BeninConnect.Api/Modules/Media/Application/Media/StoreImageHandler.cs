using BeninConnect.Shared.Application;
using BeninConnect.Modules.Media.Application.Commands;
using BeninConnect.Modules.Media.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Media.Application.Media;

public sealed class StoreImageHandler(ImageUploads uploads) : IRequestHandler<StoreImageCommand, MediaResponse>
{
    public async Task<MediaResponse> Handle(StoreImageCommand request, CancellationToken ct) =>
        new(await uploads.SaveAsync(request.Content, request.Length, ct));
}
