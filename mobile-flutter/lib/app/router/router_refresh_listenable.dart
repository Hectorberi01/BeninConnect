import 'package:flutter/foundation.dart';

/// Relance les redirections de GoRouter quand la session change.
class RouterRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}
