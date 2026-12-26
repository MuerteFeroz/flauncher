import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../models/app.dart';

/// Mantiene qué app está actualmente enfocada con el mando, para poder
/// mostrar su nombre e info relevante (versión, sección) en la barra
/// superior mientras se navega la grilla.
class FocusedAppNotifier extends ChangeNotifier {
  App? _app;
  String? _categoryName;
  Color? _categoryAccent;

  App? get app => _app;

  String? get categoryName => _categoryName;

  /// Acento ya resuelto de la categoría de [app] (ver
  /// `CategoryHeader.accentFor`), no el color de tema: así el indicador de
  /// categoría en la barra superior siempre coincide con el halo que esa
  /// misma categoría muestra en sus tarjetas, en vez de mostrar el acento
  /// de tema del launcher.
  Color? get categoryAccent => _categoryAccent;

  void show(App app, String categoryName, Color categoryAccent) {
    if (_app?.packageName == app.packageName && _categoryName == categoryName && _categoryAccent == categoryAccent) {
      return;
    }
    _app = app;
    _categoryName = categoryName;
    _categoryAccent = categoryAccent;
    notifyListeners();
  }

  void clear() {
    if (_app == null) {
      return;
    }
    _app = null;
    _categoryName = null;
    _categoryAccent = null;
    notifyListeners();
  }
}
