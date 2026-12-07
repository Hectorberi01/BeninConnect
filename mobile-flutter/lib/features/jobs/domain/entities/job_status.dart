/// État d'une offre (mêmes valeurs que l'API).
enum JobStatus {
  active,
  expired,
  hidden;

  static JobStatus fromApi(Object? value) => switch (value) {
        'Expired' => expired,
        'Hidden' => hidden,
        _ => active,
      };
}
