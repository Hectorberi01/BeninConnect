using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial;

public static class EditorialMapping
{
    public static SourceDto ToDto(EditorialSource s) =>
        new(
            s.Id, 
            s.Name, 
            s.Url, 
            s.IsEnabled, 
            s.CreatedAt, 
            s.LastFetchedAt, 
            s.LastError, 
            s.CollectedCount);
}
