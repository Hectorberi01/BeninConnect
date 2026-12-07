using BeninConnect.Modules.Media.Application;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Media.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Media.Application.Media;
using BeninConnect.Modules.Media.Contracts.Dtos;
using BeninConnect.Modules.Media.Infrastructure.Storage;

namespace BeninConnect.Modules.Media.Infrastructure;

public sealed class MediaModuleService(IMediaStorage storage, ImageUploads images, AttachmentStore attachments, MediaSettings settings, ShareSettings share) : IMediaModule
{
    public async Task<MediaUsage> UsageAsync(CancellationToken ct)
    {
        var (files, bytes) = await storage.UsageAsync(ct);
        return new MediaUsage(files, bytes);
    }

    public Task<string> SaveCleanImageAsync(Stream content, long length, long maxBytes, CancellationToken ct) =>
        images.SaveCleanAsync(content, length, maxBytes, ct);

    public Task<string> SaveImageAsync(Stream content, long length, CancellationToken ct) =>
        images.SaveAsync(content, length, ct);

    public Task<StoredAttachment> SaveAttachmentAsync(Stream content, long length, CancellationToken ct) =>
        attachments.SaveAsync(content, length, ct);

    public Task<AttachmentContent?> OpenAttachmentAsync(string name, CancellationToken ct) => attachments.OpenAsync(name, ct);

    public string? ImageUrl(string? path)
    {
        if (path is null || !path.StartsWith(ImageFile.PathPrefix, StringComparison.Ordinal))
        {
            return null;
        }

        return settings.IsS3 && !string.IsNullOrWhiteSpace(settings.S3.PublicBaseUrl)
            ? $"{settings.S3.PublicBaseUrl.TrimEnd('/')}/{path}"
            : $"{share.ApiUrl.TrimEnd('/')}/{path}";
    }
}
