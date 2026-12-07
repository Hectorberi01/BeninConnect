using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class UploadEditorialImageHandler(IMediaModule media) : IRequestHandler<UploadEditorialImageCommand, UploadedImageDto>
{
    public async Task<UploadedImageDto> Handle(UploadEditorialImageCommand request, CancellationToken ct) =>
        new(await media.SaveImageAsync(request.Content, request.Length, ct));
}
