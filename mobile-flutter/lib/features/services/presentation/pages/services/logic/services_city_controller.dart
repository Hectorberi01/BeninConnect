import 'dart:async';

import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/places/domain/entities/city.dart';
import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final servicesCityControllerProvider =
    NotifierProvider.autoDispose<ServicesCityController, City?>(ServicesCityController.new);

/// Ville « Près de » de l'accueil Services : celle du membre au départ, puis la saisie (différée de 350 ms).
class ServicesCityController extends Notifier<City?> {
  Timer? _debounce;

  @override
  City? build() {
    ref.onDispose(() => _debounce?.cancel());
    return Places.matchCity(ref.read(currentUserProvider)?.city);
  }

  void setText(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => state = Places.matchCity(text));
  }
}
