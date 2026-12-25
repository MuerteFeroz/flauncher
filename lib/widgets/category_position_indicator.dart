/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Indicador compartido de "posición dentro de la categoría" (p. ej.
/// "3 de 14 aplicaciones"), usado tanto por [CategoryRow] como por
/// [AppsGrid]: así cualquier ajuste futuro a este indicador (texto,
/// estilo, cuándo mostrar las flechas) se aplica en un solo lugar a todas
/// las categorías, en vez de repetirse y poder desalinearse entre ellas.
///
/// Se dibuja junto al título, nunca encima de las tarjetas: una flecha
/// superpuesta a una tarjeta enfocada queda tapando su logo o imagen.
class CategoryPositionIndicator extends StatelessWidget {
  final bool visible;
  final int focusedIndex;
  final int total;

  /// Si hay más elementos antes/después en el eje de navegación principal
  /// de la categoría (horizontal en una fila, posición lineal en una
  /// cuadrícula). Si es null, esa flecha no se dibuja.
  final bool? canGoBack;
  final bool? canGoForward;

  const CategoryPositionIndicator({
    super.key,
    required this.visible,
    required this.focusedIndex,
    required this.total,
    this.canGoBack,
    this.canGoForward,
  });

  @override
  Widget build(BuildContext context) {
    if (total <= 1) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(right: 16, bottom: 12),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: visible ? 1 : 0,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canGoBack != null) ...[
              Icon(Symbols.chevron_left_rounded,
                  size: 16, color: Colors.white.withOpacity(canGoBack! ? 0.6 : 0.2)),
              const SizedBox(width: 2),
            ],
            Text(
              "${focusedIndex + 1} de $total aplicaciones",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
            ),
            if (canGoForward != null) ...[
              const SizedBox(width: 2),
              Icon(Symbols.chevron_right_rounded,
                  size: 16, color: Colors.white.withOpacity(canGoForward! ? 0.6 : 0.2)),
            ],
          ],
        ),
      ),
    );
  }
}
