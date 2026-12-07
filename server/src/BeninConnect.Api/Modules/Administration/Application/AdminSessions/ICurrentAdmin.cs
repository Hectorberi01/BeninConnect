namespace BeninConnect.Modules.Administration.Application.AdminSessions;

/// <summary>Administrateur authentifié (jeton de la console, distinct de celui des membres).</summary>
public interface ICurrentAdmin
{
    Guid Id { get; }
}
