using BeninConnect.Modules.Media.Application;
using BeninConnect.Modules.Media.Domain;
using BeninConnect.Modules.Media.Application.Dtos;
using BeninConnect.Modules.Media.Application.Media;

namespace BeninConnect.Modules.Media.Infrastructure.Storage;

public sealed class LocalMediaStorage(string directory) : IMediaStorage
{
    public string Directory { get; } = directory;

    public async Task SaveAsync(string name, Stream content, string contentType, CancellationToken ct)
    {
        await using var target = File.Create(Path.Combine(Directory, name));
        await content.CopyToAsync(target, ct);
    }

    // Mode local : en pratique servi par UseStaticFiles (plus rapide).
    public Task<StoredImage?> OpenAsync(string name, CancellationToken ct)
    {
        var path = Path.Combine(Directory, name);
        return Task.FromResult(File.Exists(path)
            ? new StoredImage(File.OpenRead(path), new FileInfo(path).Length, ImageFile.ContentType(name), null)
            : null);
    }

    public Task<StoredRange?> OpenRangeAsync(string name, long from, long? to, CancellationToken ct)
    {
        var path = Path.Combine(Directory, name);
        if (!File.Exists(path))
        {
            return Task.FromResult<StoredRange?>(null);
        }

        var total = new FileInfo(path).Length;
        var end = Math.Min(to ?? total - 1, total - 1);
        if (from < 0 || from > end)
        {
            return Task.FromResult<StoredRange?>(null);
        }

        var stream = File.OpenRead(path);
        stream.Seek(from, SeekOrigin.Begin);
        return Task.FromResult<StoredRange?>(new StoredRange(stream, from, end, total, ImageFile.ContentType(name)));
    }

    public Task DeleteAsync(string name, CancellationToken ct)
    {
        File.Delete(Path.Combine(Directory, name));
        return Task.CompletedTask;
    }

    public async IAsyncEnumerable<StoredFile> ListAsync([System.Runtime.CompilerServices.EnumeratorCancellation] CancellationToken ct)
    {
        foreach (var file in new DirectoryInfo(Directory).EnumerateFiles())
        {
            ct.ThrowIfCancellationRequested();
            yield return new StoredFile(file.Name, file.Length, file.LastWriteTimeUtc);
        }

        await Task.CompletedTask;
    }

    public Task<(long Files, long Bytes)> UsageAsync(CancellationToken ct)
    {
        var files = new DirectoryInfo(Directory).EnumerateFiles().ToList();
        return Task.FromResult(((long)files.Count, files.Sum(f => f.Length)));
    }
}
