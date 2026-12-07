using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class UploadServiceImageHandler(IMediaModule media) : IRequestHandler<UploadServiceImageCommand, UploadedImageDto>
{
    public async Task<UploadedImageDto> Handle(UploadServiceImageCommand request, CancellationToken ct) =>
        new(await media.SaveCleanImageAsync(request.Content, request.Length, ServiceRules.MaxImageBytes, ct));
}
