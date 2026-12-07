namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>
/// Textes d'information affichés par l'application et la console (mise en relation, avis, obligations des prestataires).
/// TODO JURIDIQUE : faire valider ces textes et les CGU du module par un juriste avant l'ouverture.
/// </summary>
public static class ServicesLegal
{
    public const string Intermediation =
        "BéninConnect met en relation des membres. La plateforme n'est pas partie au contrat de prestation : le prix, la date et le paiement " +
        "se règlent directement entre le client et le prestataire. Aucun paiement ne transite par l'application.";

    public const string Qualifications =
        "BéninConnect ne vérifie pas les qualifications des particuliers. Le badge « Pro vérifié » indique seulement qu'un justificatif " +
        "et un numéro d'entreprise (SIRET ou IFU) ont été contrôlés par l'équipe.";

    public const string Reviews =
        "Seuls les membres ayant réalisé une prestation via BéninConnect peuvent laisser un avis (« Avis vérifié »). Chaque avis est daté. " +
        "Un avis n'est jamais retiré parce qu'il est négatif : seule une décision de modération motivée peut le masquer.";

    // TODO JURIDIQUE : obligations DAC7 (déclaration des revenus des vendeurs) à étudier si un paiement passe un jour par la plateforme.
    public const string TaxNotice =
        "Les revenus tirés de vos prestations doivent être déclarés. Renseignez-vous sur vos obligations fiscales et sociales.";

    public static readonly IReadOnlyList<(string Label, string Url)> TaxLinks =
    [
        ("impots.gouv.fr", "https://www.impots.gouv.fr/particulier/questions/je-realise-des-revenus-grace-des-plateformes-en-ligne-que-dois-je-declarer"),
        ("urssaf.fr", "https://www.urssaf.fr/accueil/particulier/beneficiaire-economie-collaborative.html")
    ];
}
