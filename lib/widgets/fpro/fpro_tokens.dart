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

/// Valores compartidos del sistema de diseño "FPro*", extraídos de los
/// números que cada componente (`FProFocusGlow`, `FProFocusBorder`,
/// `FProCardDecoration`, `FProIconButton`, `FProColorSwatch`,
/// `FProActionButton`, `FProIconBadge`) ya usaba como valor por defecto.
///
/// Este archivo NO cambia ningún valor existente: cada constante de acá es
/// exactamente el número que su componente ya tenía antes de este archivo,
/// solo que ahora nombrado y en un único lugar. El objetivo es que una futura
/// unificación de estos widgets en un solo `FProFocusFrame` (pendiente, ver
/// FPRO-07 en docs/audits/FPRO-AUD-001.md) parta de tokens compartidos en vez
/// de heredar los mismos números mágicos dispersos en 7 archivos distintos.
abstract final class FProTokens {
  // Radios de borde.
  /// Controles compactos: botón de ícono, ícono-insignia, chip seleccionable.
  static const double radiusChip = 10;

  /// Tarjetas de Ajustes (SettingsCardTile y similares).
  static const double radiusCard = 14;

  /// Contenido con imagen (banner, canales de TV); `AppCard` usa un valor
  /// propio (8) porque compone su propio borde en vez de `FProFocusBorder`.
  static const double radiusFocusBorder = 12;

  // Anchos de borde.
  static const double borderWidthIdleThin = 1;
  static const double borderWidthFocus = 2;
  static const double borderWidthSelectedAccent = 1.4;
  static const double borderWidthSelectedSwatch = 3;

  // Resplandor de foco (`FProFocusGlow`): blur/spread/opacidad.
  /// Intensidad estándar: la mayoría de los controles de Ajustes.
  static const double glowBlurStandard = 14;
  static const double glowSpreadStandard = 1;
  static const double glowOpacityStandard = 0.45;

  /// Intensidad "fuerte": tarjetas más grandes (Ajustes focusable, AppCard),
  /// donde un halo más ancho sigue leyéndose bien a distancia de TV.
  static const double glowBlurStrong = 18;

  /// `FProFocusBorder` usa una opacidad más baja que el estándar porque el
  /// halo compite con una imagen de fondo (banner/canal), no con un fondo
  /// sólido oscuro.
  static const double glowOpacityOverImage = 0.35;

  /// Chip seleccionable: algo más intenso que el estándar para que el halo
  /// se note junto al borde de acento ya coloreado (ver FPRO-04).
  static const double glowOpacitySelectable = 0.5;

  /// Círculo de color: el elemento más pequeño del sistema, necesita el
  /// resplandor más fuerte e intenso para seguir siendo visible a su tamaño.
  static const double glowSpreadSwatch = 2;
  static const double glowOpacitySwatch = 0.85;

  /// Botón de acción (diálogos de confirmación, Guardar/Cancelar).
  static const double glowOpacityActionButton = 0.55;

  // Opacidades de fondo/borde en reposo (sin foco).
  static const double idleBorderOpacityCard = 0.07;
  static const double idleBorderOpacitySelectable = 0.12;
  static const double idleBackgroundOpacityIconButton = 0.14;
  static const double activeBackgroundOpacityIconButton = 0.3;
  static const double disabledBackgroundOpacityIconButton = 0.05;
  static const double badgeBackgroundOpacity = 0.16;
  static const double selectableFillOpacity = 0.2;

  // Duraciones de animación de foco/selección.
  /// La mayoría de los controles de Ajustes (botón de ícono, círculo de
  /// color, chips seleccionables).
  static const Duration animationStandard = Duration(milliseconds: 150);

  /// Botones de acción: una transición algo más rápida, acorde a su tamaño.
  static const Duration animationFast = Duration(milliseconds: 120);
}
