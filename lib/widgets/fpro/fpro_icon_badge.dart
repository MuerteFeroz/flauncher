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

import 'package:flauncher/widgets/fpro/fpro_tokens.dart';
import 'package:flutter/material.dart';

/// Insignia de ícono "pro" de Ajustes: cuadro 40x40 con fondo tintado en el
/// color de acento (sin reaccionar al foco, a diferencia de [FProIconButton]).
/// Antes este mismo cuadro estaba duplicado letra por letra en cada tarjeta
/// de Ajustes (SettingsCardTile, SettingsSegmentedTile).
class FProIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  const FProIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withOpacity(FProTokens.badgeBackgroundOpacity),
          borderRadius: BorderRadius.circular(FProTokens.radiusChip),
        ),
        child: Icon(icon, color: color, size: iconSize),
      );
}
