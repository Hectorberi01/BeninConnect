using BeninConnect.Modules.Media.Application;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Media.Domain;
using BeninConnect.Modules.Media.Infrastructure;
using BeninConnect.Shared.Api;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Infrastructure;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.FileProviders;
using BeninConnect.Modules.Media.Application.Commands;
using BeninConnect.Modules.Media.Application.Media;
using BeninConnect.Modules.Media.Infrastructure.Storage;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Media.Api;

/// <summary>Photos (profil, couverture, publications) : disque local ou S3, servies sous /uploads.</summary>
public sealed class MediaModule : IModule, IModulePipeline
{
    private const string CacheControl = "public, max-age=31536000, immutable";

    public string Name => "Media";

    public void AddServices(WebApplicationBuilder builder)
    {
        var services = builder.Services;
        services.AddModuleHandlers("BeninConnect.Modules.Media");
        services.AddScoped<IMediaModule, MediaModuleService>();
        var formats = new MediaFormats();
        services.AddSingleton<IMediaFormats>(formats);
        services.AddSingleton<ImageUploads>();

        var media = builder.Configuration.GetSection(MediaSettings.Section).Get<MediaSettings>() ?? new MediaSettings();
        services.AddSingleton(media);
        services.AddSingleton(builder.Configuration.GetSection(OrphanCleanupSettings.Section).Get<OrphanCleanupSettings>() ?? new OrphanCleanupSettings());
        services.AddKeyedScoped<IScheduledTask, MediaOrphansTask>(MediaTasks.Orphans);
        if (media.IsS3)
        {
            services.AddSingleton(sp => S3MediaStorage.Create(media.S3, sp.GetRequiredService<TimeProvider>()));
            services.AddSingleton(sp => new AttachmentStore(S3MediaStorage.CreatePrivate(media.S3, sp.GetRequiredService<TimeProvider>()), formats));
            return;
        }

        var uploads = media.UploadsDirectory(builder.Environment.ContentRootPath);
        var attachments = media.PrivateDirectory(builder.Environment.ContentRootPath);
        Directory.CreateDirectory(uploads);
        Directory.CreateDirectory(attachments);
        services.AddSingleton<IMediaStorage>(new LocalMediaStorage(uploads));
        services.AddSingleton(new AttachmentStore(new LocalMediaStorage(attachments), formats));
    }

    public void UsePipeline(WebApplication app)
    {
        // Mode local (configuration) : photos servies comme fichiers statiques
        var media = app.Services.GetRequiredService<MediaSettings>();
        if (!media.IsS3)
        {
            app.UseStaticFiles(new StaticFileOptions
            {
                FileProvider = new PhysicalFileProvider(media.UploadsDirectory(app.Environment.ContentRootPath)),
                RequestPath = "/uploads",
                OnPrepareResponse = ctx => ctx.Context.Response.Headers.CacheControl = CacheControl,
            });
        }
    }

    /// <summary>« bytes=début-fin » ou « bytes=début- » (une seule plage) ; null sinon.</summary>
    internal static (long From, long? To)? ParseRange(string header)
    {
        if (!header.StartsWith("bytes=", StringComparison.OrdinalIgnoreCase) || header.Contains(','))
        {
            return null;
        }

        var parts = header[6..].Split('-', 2);
        if (parts.Length != 2 || !long.TryParse(parts[0], out var from) || from < 0)
        {
            return null;
        }

        if (parts[1].Length == 0)
        {
            return (from, null);
        }

        return long.TryParse(parts[1], out var to) && to >= from ? (from, to) : null;
    }

    public void MapEndpoints(IEndpointRouteBuilder app)
    {
        app.MapPost("/api/media", async (IFormFile? file, ISender s, CancellationToken ct) =>
            {
                await using var content = file?.OpenReadStream() ?? Stream.Null;
                return Results.Ok(await s.Send(new StoreImageCommand(content, file?.Length ?? 0), ct));
            })
            .WithTags("Médias")
            .RequireAuthorization()
            .RequireRateLimiting(RateLimits.Uploads)
            .DisableAntiforgery();

        app.MapPost("/api/media/video", async (IFormFile? file, ISender s, CancellationToken ct) =>
            {
                await using var content = file?.OpenReadStream() ?? Stream.Null;
                return Results.Ok(await s.Send(new StoreVideoCommand(content, file?.Length ?? 0), ct));
            })
            .WithTags("Médias")
            .RequireAuthorization()
            .RequireRateLimiting(RateLimits.Uploads)
            .DisableAntiforgery()
            .WithMetadata(new RequestSizeLimitAttribute(VideoFile.MaxBytes + 1024 * 1024));

        if (!app.ServiceProvider.GetRequiredService<MediaSettings>().IsS3)
        {
            return; // mode local : fichiers statiques, plages (Range) gérées nativement
        }

        // S3 : redirection vers l'URL publique, sinon l'API relaie le fichier (avec plages Range pour la vidéo).
        app.MapMethods("/uploads/{name}", [HttpMethods.Get, HttpMethods.Head], async (string name, IMediaStorage storage, MediaSettings settings, HttpContext http, CancellationToken ct) =>
            {
                if (!ImageFile.IsValidName(name))
                {
                    return Results.NotFound();
                }

                if (string.IsNullOrWhiteSpace(settings.S3.PublicBaseUrl) && ParseRange(http.Request.Headers.Range.ToString()) is { } range)
                {
                    if (await storage.OpenRangeAsync(name, range.From, range.To, ct) is not { } part)
                    {
                        return Results.StatusCode(StatusCodes.Status416RangeNotSatisfiable);
                    }

                    await using (part.Content)
                    {
                        http.Response.StatusCode = StatusCodes.Status206PartialContent;
                        http.Response.ContentType = part.ContentType;
                        http.Response.ContentLength = part.To - part.From + 1;
                        http.Response.Headers.ContentRange = $"bytes {part.From}-{part.To}/{part.Total}";
                        http.Response.Headers.AcceptRanges = "bytes";
                        http.Response.Headers.CacheControl = CacheControl;
                        await part.Content.CopyToAsync(http.Response.Body, ct);
                    }

                    return Results.Empty;
                }

                // ?relay=1 sur une photo HEIC : relayée par l'API (même origine que la console, qui la convertit en JPEG)
                if (http.Request.Query.ContainsKey("relay") && name.EndsWith(".heic", StringComparison.OrdinalIgnoreCase))
                {
                    if (await storage.OpenRangeAsync(name, 0, null, ct) is not { } whole)
                    {
                        return Results.NotFound();
                    }

                    http.Response.Headers.CacheControl = CacheControl;
                    http.Response.ContentLength = whole.Total;
                    return Results.Stream(whole.Content, whole.ContentType);
                }

                if (await storage.OpenAsync(name, ct) is not { } image)
                {
                    return Results.NotFound();
                }

                if (image.RedirectUrl is { } url)
                {
                    return Results.Redirect(url, permanent: true);
                }

                http.Response.Headers.CacheControl = CacheControl;
                http.Response.Headers.AcceptRanges = "bytes";
                http.Response.ContentLength = image.Length;
                return Results.Stream(image.Content!, image.ContentType);
            })
            .ExcludeFromDescription();
    }
}
