using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Domain;

/// <summary>Catégorie de service (référentiel géré dans la console). Deux niveaux : catégorie et sous-catégorie.</summary>
public sealed partial class ServiceCategory
{
    private ServiceCategory()
    {
    }

    public Guid Id { get; private set; }
    public string Slug { get; private set; } = string.Empty;
    public string Name { get; private set; } = string.Empty;

    /// <summary>Nom d'icône MaterialCommunityIcons (application et console).</summary>
    public string Icon { get; private set; } = string.Empty;

    public Guid? ParentId { get; private set; }
    public int SortOrder { get; private set; }
    public bool IsActive { get; private set; }

    /// <summary>Métier réglementé : déclaration sur l'honneur demandée, justificatif pour le badge « Pro vérifié ».</summary>
    public bool RequiresQualification { get; private set; }

    public static ServiceCategory Create(string slug, string name, string icon, Guid? parentId, int sortOrder, bool requiresQualification, Guid? id = null)
    {
        var category = new ServiceCategory { Id = id ?? Guid.CreateVersion7(), IsActive = true };
        category.Update(slug, name, icon, parentId, sortOrder, true, requiresQualification);
        return category;
    }

    public void Update(string slug, string name, string icon, Guid? parentId, int sortOrder, bool isActive, bool requiresQualification)
    {
        var s = (slug ?? string.Empty).Trim().ToLowerInvariant();
        if (!SlugPattern().IsMatch(s))
        {
            throw new DomainException("Identifiant : 2 à 50 caractères, lettres minuscules, chiffres et tirets.");
        }

        var n = (name ?? string.Empty).Trim();
        if (n.Length is < 2 or > 60)
        {
            throw new DomainException("Nom de la catégorie : 2 à 60 caractères.");
        }

        if (parentId == Id)
        {
            throw new DomainException("Une catégorie ne peut pas être sa propre catégorie parente.");
        }

        Slug = s;
        Name = n;
        Icon = string.IsNullOrWhiteSpace(icon) ? "briefcase-outline" : ServiceRules.Clean(icon, 60);
        ParentId = parentId;
        SortOrder = sortOrder;
        IsActive = isActive;
        RequiresQualification = requiresQualification;
    }

    /// <summary>Identifiant stable des catégories d'origine (même valeur sur tous les serveurs).</summary>
    public static Guid SeedId(string slug) => new(MD5.HashData(Encoding.UTF8.GetBytes($"beninconnect/services/{slug}")));

    [GeneratedRegex("^[a-z0-9-]{2,50}$")]
    private static partial Regex SlugPattern();
}
