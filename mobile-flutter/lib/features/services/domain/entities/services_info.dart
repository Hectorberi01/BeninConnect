/// Lien utile (impôts, déclaration d'activité).
typedef TaxLink = ({String label, String url});

/// Textes d'information fournis par le serveur.
class ServicesInfo {
  const ServicesInfo({
    required this.intermediation,
    required this.qualifications,
    required this.reviews,
    required this.taxNotice,
    required this.taxLinks,
  });

  final String intermediation;
  final String qualifications;
  final String reviews;
  final String taxNotice;
  final List<TaxLink> taxLinks;
}
