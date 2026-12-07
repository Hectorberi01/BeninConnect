namespace BeninConnect.Modules.Services.Domain;

/// <summary>Catégories d'origine, créées si le référentiel est vide.</summary>
public static class ServiceCatalog
{
    private sealed record Seed(string Slug, string Name, string Icon, bool Qualified = false);

    private static readonly (Seed Parent, Seed[] Children)[] Tree =
    [
        (new("beaute", "Beauté", "face-woman-shimmer"),
        [
            new("coiffure", "Coiffure", "hair-dryer", true), new("tresses-locks", "Tresses et locks", "spa"),
            new("manucure", "Manucure et ongles", "hand-back-left"), new("maquillage", "Maquillage", "lipstick"),
            new("esthetique", "Soins esthétiques", "face-woman", true)
        ]),
        (new("maison", "Maison", "home-outline"),
        [
            new("menage", "Ménage", "broom"), new("peinture", "Peinture", "format-paint"), new("plomberie", "Plomberie", "pipe-wrench"),
            new("electricite", "Électricité", "flash", true), new("bricolage", "Bricolage et montage", "hammer-screwdriver"),
            new("jardinage", "Jardinage", "flower-outline")
        ]),
        (new("transport", "Transport", "truck-outline"),
        [
            new("demenagement", "Déménagement", "truck-delivery", true), new("livraison", "Livraison et courses", "package-variant"),
            new("chauffeur", "Chauffeur", "car")
        ]),
        (new("cours", "Cours", "school-outline"),
        [
            new("soutien-scolaire", "Soutien scolaire", "book-open-variant"), new("langues", "Langues", "translate"),
            new("musique", "Musique", "music")
        ]),
        (new("evenements", "Événements", "party-popper"),
        [
            new("traiteur", "Traiteur", "silverware-fork-knife"), new("patisserie", "Pâtisserie", "cake-variant"),
            new("photographie", "Photographie et vidéo", "camera"), new("animation", "DJ et animation", "music-circle"),
            new("decoration", "Décoration", "balloon")
        ]),
        (new("services-pratiques", "Services pratiques", "toolbox-outline"),
        [
            new("traduction", "Traduction", "translate-variant"), new("couture", "Couture et retouches", "needle"),
            new("informatique", "Informatique et dépannage", "laptop"), new("demarches", "Démarches administratives", "file-document-outline")
        ]),
        (new("aide-personne", "Aide à la personne", "hand-heart-outline"),
        [
            new("garde-enfants", "Garde d'enfants", "baby-face-outline", true), new("aide-domicile", "Aide aux seniors", "human-cane")
        ])
    ];

    public static IEnumerable<ServiceCategory> Create()
    {
        var order = 0;
        foreach (var (parent, children) in Tree)
        {
            var p = ServiceCategory.Create(parent.Slug, parent.Name, parent.Icon, null, order++ * 100, parent.Qualified, ServiceCategory.SeedId(parent.Slug));
            yield return p;
            var child = 0;
            foreach (var c in children)
            {
                yield return ServiceCategory.Create(c.Slug, c.Name, c.Icon, p.Id, p.SortOrder + ++child, c.Qualified, ServiceCategory.SeedId(c.Slug));
            }
        }
    }
}
