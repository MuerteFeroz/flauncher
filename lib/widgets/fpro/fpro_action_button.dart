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

/// Botón de acción con estilo "pro": a diferencia de un `ElevatedButton` o
/// `OutlinedButton` de Material por defecto, que apenas muestran el foco del
/// mando sobre un fondo de color, este widget dibuja un anillo y un
/// resplandor bien visibles al enfocarse, y atenúa fondo/texto cuando
/// [onPressed] es nulo (acción deshabilitada). Antes este mismo widget
/// estaba duplicado como clase completa en el formulario de Secciones, y el
/// diálogo de confirmación ni siquiera lo usaba (sus botones no mostraban
/// ningún foco visible con el mando).
class FProActionButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool autofocus;
  // "Cancelar" no es un botón sólido: es una acción secundaria con solo un
  // borde sutil, para bajar el ruido visual junto a la acción principal.
  final bool filled;

  const FProActionButton({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
    this.autofocus = false,
    this.filled = true,
  });

  @override
  State<FProActionButton> createState() => _FProActionButtonState();
}

class _FProActionButtonState extends State<FProActionButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final Color background = widget.filled
        ? (enabled ? widget.color : Colors.white.withOpacity(0.08))
        : Colors.transparent;
    // Con fondo sólido el color de texto se decide por la luminancia de
    // widget.color: un verde o amarillo claro con texto blanco fijo cae por
    // debajo de 4.5:1 de contraste (p. ej. greenAccent[700] da ~2.2:1).
    final Color textColor = widget.filled
        ? (enabled
            ? (ThemeData.estimateBrightnessForColor(widget.color) == Brightness.light
                ? Colors.black87
                : Colors.white)
            : Colors.white.withOpacity(0.35))
        : (enabled ? Colors.white.withOpacity(0.85) : Colors.white.withOpacity(0.3));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        autofocus: widget.autofocus,
        canRequestFocus: enabled,
        onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: FProTokens.animationFast,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(FProTokens.radiusCard),
            border: Border.all(
              color: _hasFocus
                  ? Colors.white
                  : (widget.filled ? Colors.transparent : Colors.white.withOpacity(0.18)),
              width: FProTokens.borderWidthFocus,
            ),
            boxShadow: FProFocusGlow.of(
              active: _hasFocus,
              color: widget.color,
              blurRadius: FProTokens.glowBlurStrong,
              opacity: FProTokens.glowOpacityActionButton,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
      ),
    );
  }
}
