/// État de la suppression du compte.
class DeleteAccountState {
  const DeleteAccountState({this.isDeleting = false, this.error});

  final bool isDeleting;
  final String? error;
}
