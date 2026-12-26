import 'package:flauncher/models/app.dart';
import 'package:flauncher/providers/focused_app_notifier.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Nombre e info relevante (sección, versión) de la app que tiene el foco
/// del mando en ese momento, mostrado en la barra superior.
class FocusedAppInfoBar extends StatelessWidget {
  const FocusedAppInfoBar({super.key});

  @override
  Widget build(BuildContext context) {
    final App? app = context.select<FocusedAppNotifier, App?>((n) => n.app);
    final categoryName = context.select<FocusedAppNotifier, String?>((n) => n.categoryName);
    final Color? categoryAccent = context.select<FocusedAppNotifier, Color?>((n) => n.categoryAccent);
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      // Sin ninguna app enfocada (p. ej. al abrir el launcher, o con foco en
      // el banner destacado) la barra quedaba en blanco del lado izquierdo:
      // mostrar la identidad del launcher ahí evita ese vacío.
      child: app == null
          ? Padding(
              key: const ValueKey("empty"),
              padding: const EdgeInsets.only(left: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "FLauncher",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                      shadows: const [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 8)],
                    ),
                  ),
                  Text(
                    "Pro",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: accent,
                      shadows: const [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 8)],
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              key: ValueKey(app.packageName),
              padding: const EdgeInsets.only(left: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    app.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      shadows: const [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 8)],
                    ),
                  ),
                  if (categoryName != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(right: 6),
                          // Color de la categoría en sí (coherente con el halo
                          // que esa misma categoría muestra en sus tarjetas),
                          // no el acento de tema del launcher.
                          decoration: BoxDecoration(color: categoryAccent ?? accent, shape: BoxShape.circle),
                        ),
                        Text(
                          categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                            shadows: const [Shadow(color: Colors.black54, offset: Offset(0, 1), blurRadius: 6)],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}
