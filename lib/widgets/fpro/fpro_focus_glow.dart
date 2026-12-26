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

/// Primer bloque del sistema de diseño "FPro*": el resplandor de foco (halo
/// de color detrás del borde de acento) que ya comparten todos los controles
/// enfocables de Ajustes y las tarjetas de apps. Antes cada widget repetía el
/// mismo ternario `focused ? [BoxShadow(...)] : null` por separado, con el
/// riesgo de que alguno quedara afuera sin que se notara (fue justo lo que
/// pasó con los botones de ícono, antes de unificarse en el commit
/// e748ebb). Centralizarlo no cambia ningún valor existente: cada llamado
/// conserva su propio color, blurRadius y spreadRadius.
abstract final class FProFocusGlow {
  static List<BoxShadow>? of({
    required bool active,
    required Color color,
    double blurRadius = FProTokens.glowBlurStandard,
    double spreadRadius = FProTokens.glowSpreadStandard,
    double opacity = FProTokens.glowOpacityStandard,
  }) {
    if (!active) return null;
    return [BoxShadow(color: color.withOpacity(opacity), blurRadius: blurRadius, spreadRadius: spreadRadius)];
  }
}
