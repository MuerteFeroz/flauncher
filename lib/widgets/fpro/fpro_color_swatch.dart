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
import 'package:material_symbols_icons/symbols.dart';

/// Círculo de color "pro" de Ajustes (paleta de categorías, Tema de color):
/// aro blanco si está seleccionado, aro + resplandor de foco si tiene el
/// mando encima, e icono de "auto" cuando [color] es null (color automático
/// derivado del tema). Antes este mismo widget estaba duplicado letra por
/// letra en el diálogo de "Tema de color" y en el formulario de Secciones.
class FProColorSwatch extends StatefulWidget {
  final Color? color;
  final Color displayColor;
  final bool selected;
  final VoidCallback onTap;
  final bool autofocus;
  final double size;
  final double glowBlurRadius;
  final Color autoIconColor;

  const FProColorSwatch({
    super.key,
    required this.color,
    required this.displayColor,
    required this.selected,
    required this.onTap,
    this.autofocus = false,
    this.size = 40,
    this.glowBlurRadius = FProTokens.glowBlurStandard,
    this.autoIconColor = Colors.white,
  });

  @override
  State<FProColorSwatch> createState() => _FProColorSwatchState();
}

class _FProColorSwatchState extends State<FProColorSwatch> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      autofocus: widget.autofocus,
      borderRadius: BorderRadius.circular(widget.size / 2),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: widget.onTap,
      onFocusChange: (focused) => setState(() => _hasFocus = focused),
      child: AnimatedContainer(
        duration: FProTokens.animationStandard,
        width: widget.size,
        height: widget.size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.displayColor,
          border: Border.all(
            color: widget.selected ? Colors.white : (_hasFocus ? Colors.white : Colors.transparent),
            width: widget.selected ? FProTokens.borderWidthSelectedSwatch : FProTokens.borderWidthFocus,
          ),
          boxShadow: FProFocusGlow.of(
            active: _hasFocus,
            color: widget.displayColor,
            blurRadius: widget.glowBlurRadius,
            spreadRadius: FProTokens.glowSpreadSwatch,
            opacity: FProTokens.glowOpacitySwatch,
          ),
        ),
        child: widget.color == null
            ? Icon(Symbols.auto_awesome_rounded, size: 16, color: widget.autoIconColor)
            : (widget.selected ? const Icon(Symbols.check_rounded, size: 18, color: Colors.white) : null),
      ),
    );
  }
}
