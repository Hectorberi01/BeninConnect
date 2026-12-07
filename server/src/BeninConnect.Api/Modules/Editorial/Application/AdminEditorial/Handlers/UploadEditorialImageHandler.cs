using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class UploadEditorialImageHandler(IMediaModule media) : IRequestHandler<UploadEditorialImageCommand, UploadedImageDto>
{
    public async Task<UploadedImageDto> Handle(UploadEditorialImageCommand request, CancellationToken ct) =>
        new(await media.SaveImageAsync(request.Content, request.Length, ct));
}
