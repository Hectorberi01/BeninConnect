using System.Net;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class LlmSettings
{
    public string? ApiKey { get; set; }
    public string Model { get; set; } = "claude-haiku-5-5";
    public string BaseUrl { get; set; } = "https://api.anthropic.com";
    public int MaxTokens { get; set; } = 600;
}
