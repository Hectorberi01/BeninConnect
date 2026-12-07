/// Option d'un champ de sélection.
class SelectOption<T> {
  const SelectOption({required this.value, required this.label, this.description});

  final T value;
  final String label;
  final String? description;
}
