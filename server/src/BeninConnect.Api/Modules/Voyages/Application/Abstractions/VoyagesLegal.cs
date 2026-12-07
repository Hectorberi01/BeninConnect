namespace BeninConnect.Modules.Voyages.Application.Abstractions;

/// <summary>
/// Règles affichées dans l'application et la console.
/// TODO JURIDIQUE : faire relire ces textes et la section des CGU (docs/modules/VOYAGES.md) avant l'ouverture.
/// </summary>
public static class VoyagesLegal
{
    public const string Intermediation =
        "BéninConnect met en relation des voyageurs et des expéditeurs. La plateforme n'est ni transporteur ni commissionnaire : " +
        "elle ne transporte rien et aucun paiement ne transite par l'application. Le prix est indicatif et se règle entre membres.";

    public const string TravelerResponsibility =
        "Le voyageur est personnellement responsable de ce qu'il transporte et déclare en douane. Respectez les règles douanières " +
        "des pays de départ et d'arrivée.";

    public static readonly IReadOnlyList<string> ProhibitedItems =
    [
        "Stupéfiants et substances illicites",
        "Armes, munitions, objets tranchants",
        "Argent liquide",
        "Médicaments sans ordonnance",
        "Contrefaçons",
        "Produits périssables",
        "Objets de valeur non déclarés",
        "Colis fermés dont le contenu n'a pas été vérifié"
    ];

    public static readonly IReadOnlyList<string> TravelerAdvice =
    [
        "Ouvrez et vérifiez chaque colis à la remise : n'acceptez jamais un colis fermé.",
        "Prenez une photo du contenu au moment de la remise.",
        "Refusez en cas de doute, sans avoir à vous justifier.",
        "À la livraison, demandez le code à 6 chiffres au destinataire : c'est la preuve de la remise."
    ];

    public static readonly IReadOnlyList<(string Label, string Url)> CustomsLinks =
    [
        ("Douane française : franchises des voyageurs", "https://www.douane.gouv.fr/fiche/franchises-douanieres-et-fiscales-en-quantites-et-en-valeurs"),
        ("Douanes du Bénin", "https://douanes.gouv.bj")
    ];
}
