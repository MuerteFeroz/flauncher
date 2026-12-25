import 'package:flauncher/app_colors.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';

/// Encabezado de categoría con una barra de acento de color, al estilo de
/// filas de plataformas como Netflix o Prime Video.
class CategoryHeader extends StatelessWidget {
  final Category category;

  const CategoryHeader({super.key, required this.category});

  /// Colores de categoría por defecto (sin acento de tema): se usan sólo
  /// como último respaldo, por ejemplo en vistas sin acceso a Settings.
  static const Map<String, Color> defaultAccentByName = {
    "Favoritos": FLauncherColors.amber,
    "Streaming": FLauncherColors.categoryStreaming,
    "Juegos": FLauncherColors.categoryGames,
    "Herramientas": FLauncherColors.categoryTools,
  };

  static Color accentFor(Category category, {Color? themeAccent}) =>
      category.color ??
      (themeAccent != null ? FLauncherColors.themeDefaultAccents(themeAccent)[category.name] : null) ??
      defaultAccentByName[category.name] ??
      FLauncherColors.cyan;

  @override
  Widget build(BuildContext context) {
    final themeAccent = context.select<SettingsService, Color>((s) => s.highlightColor);
    final accent = accentFor(category, themeAccent: themeAccent);

    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 22,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            category.name,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              shadows: const [Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 8)],
            ),
          ),
        ],
      ),
    );
  }
}
