import 'package:flutter/foundation.dart';

import '../models/app.dart';

/// Mantiene qué app está actualmente enfocada con el mando, para poder
/// mostrar su nombre e info relevante (versión, sección) en la barra
/// superior mientras se navega la grilla.
class FocusedAppNotifier extends ChangeNotifier {
  App? _app;
  String? _categoryName;

  App? get app => _app;

  String? get categoryName => _categoryName;

  void show(App app, String categoryName) {
    if (_app?.packageName == app.packageName && _categoryName == categoryName) {
      return;
    }
    _app = app;
    _categoryName = categoryName;
    notifyListeners();
  }

  void clear() {
    if (_app == null) {
      return;
    }
    _app = null;
    _categoryName = null;
    notifyListeners();
  }
}
