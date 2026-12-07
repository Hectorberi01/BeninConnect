/// Lecture souple des champs JSON.
extension ServiceJson on Map<String, Object?> {
  String str(String key) => this[key] as String? ?? '';

  String? optStr(String key) {
    final value = this[key] as String?;
    return value == null || value.isEmpty ? null : value;
  }

  double dbl(String key) => (this[key] as num?)?.toDouble() ?? 0;

  double? optDbl(String key) => (this[key] as num?)?.toDouble();

  int integer(String key) => (this[key] as num?)?.toInt() ?? 0;

  int? optInt(String key) => (this[key] as num?)?.toInt();

  bool flag(String key) => this[key] as bool? ?? false;

  DateTime date(String key) => DateTime.tryParse(this[key] as String? ?? '')?.toLocal() ?? DateTime.now();

  DateTime? optDate(String key) => DateTime.tryParse(this[key] as String? ?? '')?.toLocal();

  List<Map<String, Object?>> maps(String key) => (this[key] as List<Object?>? ?? const []).cast<Map<String, Object?>>();

  List<String> strings(String key) => (this[key] as List<Object?>? ?? const []).cast<String>();
}
