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

import 'package:flauncher/app_colors.dart';
import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flutter/material.dart';

/// Decoración de tarjeta "pro" de Ajustes: fondo [FLauncherColors.surface] y
/// borde sutil blanco. Antes este mismo [BoxDecoration] estaba duplicado
/// letra por letra en cada panel estático de Ajustes.
class FProCardDecoration {
  FProCardDecoration._();

  static BoxDecoration plain({
    double radius = 14,
    double borderOpacity = 0.07,
    List<BoxShadow>? boxShadow,
  }) =>
      BoxDecoration(
        color: FLauncherColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withOpacity(borderOpacity)),
        boxShadow: boxShadow,
      );

  /// Variante que reacciona al foco: fondo [FLauncherColors.surface] siempre
  /// presente y borde + resplandor en el color de acento cuando [active] es
  /// true. Antes este mismo [BoxDecoration] estaba duplicado letra por letra
  /// en cada tarjeta enfocable de Ajustes (SettingsCardTile,
  /// SettingsSegmentedTile, el slider de oscurecimiento, la tarjeta vacía de
  /// categoría).
  static BoxDecoration focusable({
    required bool active,
    required Color accent,
    double radius = 14,
    double idleBorderOpacity = 0.07,
    double blurRadius = 18,
    double spreadRadius = 1,
    double glowOpacity = 0.45,
  }) =>
      BoxDecoration(
        color: FLauncherColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: active ? accent : Colors.white.withOpacity(idleBorderOpacity),
          width: active ? 2 : 1,
        ),
        boxShadow: FProFocusGlow.of(
          active: active,
          color: accent,
          blurRadius: blurRadius,
          spreadRadius: spreadRadius,
          opacity: glowOpacity,
        ),
      );

  /// Variante "chip seleccionable": fondo tenue y oscuro cuando no está
  /// seleccionada, tinte del acento cuando sí, y borde blanco + resplandor
  /// al enfocarla. Antes este mismo [BoxDecoration] estaba duplicado letra
  /// por letra entre los chips de "Tamaño de tarjetas" y las tarjetas de
  /// "Distribución" (Fila/Cuadrícula) de Secciones.
  static BoxDecoration selectable({
    required bool selected,
    required bool hasFocus,
    required Color accent,
    double radius = 10,
    double selectedFillOpacity = 0.2,
    double glowOpacity = 0.5,
  }) =>
      BoxDecoration(
        color: selected ? accent.withOpacity(selectedFillOpacity) : const Color(0xFF1C212B),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: selected ? accent : (hasFocus ? Colors.white : Colors.white.withOpacity(0.12)),
          width: selected ? 1.4 : (hasFocus ? 2 : 1),
        ),
        boxShadow: FProFocusGlow.of(active: hasFocus, color: accent, opacity: glowOpacity),
      );
}
