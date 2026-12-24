import 'package:flauncher/app_colors.dart';
import 'package:flutter/material.dart';

/// Encabezado de categoría con una barra de acento de color, al estilo de
/// filas de plataformas como Netflix o Prime Video.
class CategoryHeader extends StatelessWidget {
  final String name;

  const CategoryHeader({super.key, required this.name});

  static const Map<String, Color> _accentByName = {
    "Favoritos": FLauncherColors.amber,
    "Streaming": FLauncherColors.categoryStreaming,
    "Juegos": FLauncherColors.categoryGames,
    "Herramientas": FLauncherColors.categoryTools,
  };

  Color get _accent => _accentByName[name] ?? FLauncherColors.cyan;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 16, bottom: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 22,
              decoration: BoxDecoration(
                color: _accent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              name,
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
