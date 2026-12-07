using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Domain.AdminUsers;

/// <summary>Compte de la console d'administration : distinct des membres de l'application.</summary>
public sealed class AdminUser
{
    private AdminUser()
    {
    }

    public Guid Id { get; private set; }
    public string Email { get; private set; } = string.Empty;
    public string DisplayName { get; private set; } = string.Empty;
    public string PasswordHash { get; private set; } = string.Empty;
    public AdminRole Role { get; private set; }
    public bool IsActive { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public DateTimeOffset? LastLoginAt { get; private set; }

    public static AdminUser Create(Guid id, string email, string displayName, string passwordHash, AdminRole role, DateTimeOffset now)
    {
        if (string.IsNullOrWhiteSpace(displayName))
        {
            throw new DomainException("Le nom est obligatoire.");
        }

        return new AdminUser
        {
            Id = id,
            Email = NormalizeEmail(email),
            DisplayName = displayName.Trim(),
            PasswordHash = passwordHash,
            Role = role,
            IsActive = true,
            CreatedAt = now
        };
    }

    public static string NormalizeEmail(string email) => EmailAddress.Normalize(email);

    public void RecordLogin(DateTimeOffset now) => LastLoginAt = now;

    public void ChangePassword(string passwordHash) => PasswordHash = passwordHash;

    /// <summary>Vrai si ce changement retire un SuperAdmin actif (le handler vérifie qu'il en reste un autre).</summary>
    public bool LosesActiveSuperAdmin(AdminRole role, bool isActive) =>
        Role == AdminRole.SuperAdmin && IsActive && (role != AdminRole.SuperAdmin || !isActive);

    /// <param name="actorId">Admin qui fait la modification : il ne change ni son propre rôle ni son activation.</param>
    public void Update(Guid actorId, string displayName, AdminRole role, bool isActive)
    {
        if (actorId == Id && (role != Role || !isActive))
        {
            throw new DomainException("Vous ne pouvez pas modifier votre propre rôle ni désactiver votre compte.");
        }

        DisplayName = string.IsNullOrWhiteSpace(displayName) ? DisplayName : displayName.Trim();
        Role = role;
        IsActive = isActive;
    }
}
