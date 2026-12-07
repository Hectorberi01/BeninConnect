using System.Net;
using BeninConnect.Modules.Editorial.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application.Abstractions;

public interface IEditorialDb : IModuleDb
{
    DbSet<ContentCandidate> Candidates { get; }

    DbSet<EditorialSource> Sources { get; }
}
