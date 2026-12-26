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
import 'package:flauncher/widgets/fpro/fpro_tokens.dart';
import 'package:flutter/material.dart';

/// Borde de foco "pro" sobre contenido con imagen (banner destacado,
/// tarjetas de canales de TV, tarjetas de apps): borde neutro + resplandor en
/// [color] (el acento de categoría/tema) cuando [active], sin fondo propio (a
/// diferencia de [FProCardDecoration], pensado para tarjetas de Ajustes con
/// fondo sólido). Antes el borde se dibujaba también en [color]: sobre
/// imágenes de marca con su propio color (p. ej. el naranja de Crunchyroll),
/// terminaba compitiendo con él en vez de distinguirse. Separar ambos roles
/// (borde = foco, siempre igual; halo = identidad de categoría) es más claro.
class FProFocusBorder {
  FProFocusBorder._();

  static BoxDecoration of({
    required bool active,
    required Color color,
    double radius = FProTokens.radiusFocusBorder,
    double width = FProTokens.borderWidthFocus,
    double blurRadius = FProTokens.glowBlurStandard,
    double spreadRadius = FProTokens.glowSpreadStandard,
    double glowOpacity = FProTokens.glowOpacityOverImage,
    Color borderColor = Colors.white,
  }) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: active ? borderColor : Colors.transparent, width: width),
        boxShadow: FProFocusGlow.of(
          active: active,
          color: color,
          blurRadius: blurRadius,
          spreadRadius: spreadRadius,
          opacity: glowOpacity,
        ),
      );
}
