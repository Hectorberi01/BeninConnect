namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>Section « Services » : réglages techniques (catégories, mots-clés et seuils se règlent dans la console).</summary>
public sealed class ServicesOptions
{
    public const string Section = "Services";

    public int ReviewReminderHours { get; set; } = 24;

    /// <summary>Prestataires examinés au plus par recherche (tri et distance calculés ensuite).</summary>
    public int SearchCandidates { get; set; } = 1000;
}
