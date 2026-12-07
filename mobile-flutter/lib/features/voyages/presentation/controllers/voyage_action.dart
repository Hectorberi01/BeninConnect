import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyages_refresh.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lance une action Voyages : message de succès, rechargement ; vrai si elle réussit.
Future<bool> runVoyageAction(WidgetRef ref, Future<void> Function() action, {required String success}) async {
  try {
    await action();
    VoyagesRefresh.all(ref);
    AppToast.show(success, kind: ToastKind.success);
    return true;
  } catch (error) {
    AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    return false;
  }
}
