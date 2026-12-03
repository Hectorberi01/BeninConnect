using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace BeninConnect.Shared.Infrastructure;

public static class ConcurrencyExtensions
{
    /// <summary>
    /// Verrou optimiste sur la colonne système PostgreSQL xmin (aucune colonne ajoutée) : de deux modifications
    /// simultanées de la même ligne, la seconde échoue (DbUpdateConcurrencyException → HTTP 409).
    /// </summary>
    public static EntityTypeBuilder<T> HasRowVersion<T>(this EntityTypeBuilder<T> e)
        where T : class
    {
        e.Property<uint>("RowVersion").IsRowVersion();
        return e;
    }
}
