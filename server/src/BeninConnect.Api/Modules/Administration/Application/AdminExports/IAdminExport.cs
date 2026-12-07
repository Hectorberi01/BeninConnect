namespace BeninConnect.Modules.Administration.Application;

/// <summary>Export CSV de la console (rôle Comptable) : lignes fournies par les contrats des modules. Kind : nom dans l'URL.</summary>
public interface IAdminExport
{
    string Kind { get; }

    /// <summary>Première ligne : en-têtes.</summary>
    Task<List<string[]>> RowsAsync(CancellationToken ct);
}
