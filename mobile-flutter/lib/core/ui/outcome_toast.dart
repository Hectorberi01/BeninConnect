import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';

/// Affiche le message d'un résultat ; renvoie vrai en cas de succès.
bool showOutcome(ActionOutcome outcome) {
  AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
  return outcome.isSuccess;
}
