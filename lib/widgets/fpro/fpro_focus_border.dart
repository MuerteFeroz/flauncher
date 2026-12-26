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

import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flutter/material.dart';

/// Borde de foco "pro" sobre contenido con imagen (banner destacado,
/// tarjetas de canales de TV, tarjetas de apps): borde de acento + resplandor
/// cuando [active], sin fondo propio (a diferencia de [FProCardDecoration],
/// pensado para tarjetas de Ajustes con fondo sólido). Antes este mismo
/// [BoxDecoration] estaba repetido letra por letra en cada una.
class FProFocusBorder {
  FProFocusBorder._();

  static BoxDecoration of({
    required bool active,
    required Color color,
    double radius = 12,
    double width = 3,
    double blurRadius = 14,
    double spreadRadius = 1,
    double glowOpacity = 0.45,
  }) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: active ? color : Colors.transparent, width: width),
        boxShadow: FProFocusGlow.of(
          active: active,
          color: color,
          blurRadius: blurRadius,
          spreadRadius: spreadRadius,
          opacity: glowOpacity,
        ),
      );
}
