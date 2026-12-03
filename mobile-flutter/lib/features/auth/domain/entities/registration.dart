/// Données d'inscription d'un nouveau membre.
class Registration {
  const Registration({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.country,
    required this.city,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String country;
  final String city;
  final String password;
}
