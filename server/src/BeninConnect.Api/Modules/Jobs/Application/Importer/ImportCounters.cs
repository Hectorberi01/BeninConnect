namespace BeninConnect.Modules.Jobs.Application.Importer;

/// <summary>Compteurs d'un import.</summary>
public sealed class ImportCounters
{
    public int Fetched;
    public int Added;
    public int Updated;
    public int Duplicates;
    public int Hidden;

    public void Add(ImportCounters c)
    {
        Fetched += c.Fetched;
        Added += c.Added;
        Updated += c.Updated;
        Duplicates += c.Duplicates;
        Hidden += c.Hidden;
    }
}
