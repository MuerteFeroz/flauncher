import 'package:flutter/material.dart';

/// Paleta de identidad visual de FLauncherPro.
/// Ver docs/visual-identity-brief.md para el brief completo.
class FLauncherColors {
  FLauncherColors._();

  static const Color background = Color(0xFF0B0E14);
  static const Color surface = Color(0xFF151922);
  static const Color card = Color(0xFF1C212C);
  static const Color amber = Color(0xFFF5A623);
  static const Color cyan = Color(0xFF00E5C7);

  static const Color categoryStreaming = Color(0xFF5B6EF5);
  static const Color categoryGames = Color(0xFF2ECC71);
  static const Color categoryTools = Color(0xFF7C8699);

  /// Paleta compartida por los selectores de color (categorías, resaltado de foco).
  static const List<Color> accentPalette = [
    Color(0xFFF5A623), // ámbar
    Color(0xFF00E5C7), // cian
    Color(0xFF5B6EF5), // azul-violeta
    Color(0xFF2ECC71), // verde esmeralda
    Color(0xFF7C8699), // gris pizarra
    Color(0xFFE74C3C), // rojo
    Color(0xFFE91E8C), // rosa
    Color(0xFF9B59B6), // púrpura
    Color(0xFF3498DB), // azul cielo
    Color(0xFFFF8A00), // naranja
  ];
}
