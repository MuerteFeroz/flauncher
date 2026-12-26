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

/// Envoltorio de foco "pro": centraliza el patrón que `FProIconButton`,
/// `FProColorSwatch`, `FProActionButton` y los selectores de chip de
/// Secciones repetían cada uno por su cuenta — un `InkWell` que trackea
/// `hasFocus` en un `setState`, envolviendo un `AnimatedContainer` cuya
/// decoración depende de ese estado. Antes, una corrección al propio
/// mecanismo de foco (como pasó con el resplandor, ausente al principio en
/// los botones de ícono) tenía que repetirse en cada copia por separado.
///
/// No intenta cubrir todo widget enfocable del sistema: `AppCard` y
/// `SettingsCardTile` quedan fuera a propósito, porque su estructura difiere
/// lo suficiente (imagen + `Stack`, o el chequeo de
/// `FocusHighlightMode.traditional`) como para que forzarlos acá sea un
/// rediseño, no una unificación de un patrón ya idéntico.
class FProFocusFrame extends StatefulWidget {
  final Widget? child;

  /// Construye la decoración a partir de si el frame tiene foco (y está
  /// habilitado). El llamador decide el resto: color, borde, resplandor.
  final BoxDecoration Function(bool hasFocus) decorationBuilder;

  final VoidCallback? onTap;
  final bool autofocus;
  final bool enabled;

  /// Si puede recibir foco del mando incluso cuando [enabled] es false.
  /// `FProIconButton`/`FProColorSwatch` originalmente dejaban el control
  /// enfocable aunque estuviera deshabilitado (solo sin resplandor ni
  /// acción); `FProActionButton` en cambio lo sacaba del todo de la
  /// navegación. Este wrapper no decide por su cuenta: cada migración
  /// conserva el comportamiento que ya tenía.
  final bool canRequestFocus;

  final Duration duration;
  final double? width;
  final double? height;
  final AlignmentGeometry alignment;

  /// Radio de los "ripples" del `InkWell`; si es null y [customBorder] no se
  /// da, usa el valor por defecto de Material (rectangular, sin recorte).
  final BorderRadius? inkBorderRadius;

  /// Para formas no rectangulares (p. ej. `CircleBorder()` en
  /// `FProColorSwatch`). Si se da, tiene prioridad sobre [inkBorderRadius].
  final ShapeBorder? customBorder;

  final Color? splashColor;

  /// Se llama además de actualizar el estado interno; `AppCard` y otros
  /// widgets con efectos secundarios en el foco (notificar un provider,
  /// hacer scroll) lo necesitan incluso cuando no usan este wrapper.
  final ValueChanged<bool>? onFocusChange;

  const FProFocusFrame({
    super.key,
    this.child,
    required this.decorationBuilder,
    this.onTap,
    this.autofocus = false,
    this.enabled = true,
    this.canRequestFocus = true,
    this.duration = FProTokens.animationStandard,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.inkBorderRadius,
    this.customBorder,
    this.splashColor,
    this.onFocusChange,
  });

  @override
  State<FProFocusFrame> createState() => _FProFocusFrameState();
}

class _FProFocusFrameState extends State<FProFocusFrame> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _hasFocus && widget.enabled;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        autofocus: widget.autofocus,
        canRequestFocus: widget.canRequestFocus,
        borderRadius: widget.customBorder == null ? widget.inkBorderRadius : null,
        customBorder: widget.customBorder,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: widget.splashColor,
        onTap: widget.enabled ? widget.onTap : null,
        onFocusChange: (focused) {
          setState(() => _hasFocus = focused);
          widget.onFocusChange?.call(focused);
        },
        child: AnimatedContainer(
          duration: widget.duration,
          width: widget.width,
          height: widget.height,
          alignment: widget.alignment,
          decoration: widget.decorationBuilder(active),
          child: widget.child,
        ),
      ),
    );
  }
}
