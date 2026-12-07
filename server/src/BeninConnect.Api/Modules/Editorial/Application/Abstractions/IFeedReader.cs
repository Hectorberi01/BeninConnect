using System.Net;

namespace BeninConnect.Modules.Editorial.Application;

public interface IFeedReader
{
    Task<IReadOnlyList<FeedItem>> ReadAsync(string url, int max, CancellationToken ct);
}
