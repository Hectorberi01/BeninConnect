using System.Net;
using BeninConnect.Modules.Editorial.Application.Dtos;

namespace BeninConnect.Modules.Editorial.Application.Abstractions;

public interface IFeedReader
{
    Task<IReadOnlyList<FeedItem>> ReadAsync(string url, int max, CancellationToken ct);
}
