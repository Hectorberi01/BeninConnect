using System.Net;
using System.Security.Cryptography;
using System.Text;

namespace BeninConnect.Modules.Editorial.Application.Dtos;

/// <summary>Article d'un flux RSS / Atom (lien absolu).</summary>
public sealed record FeedItem(string Title, string Url, string Summary);
