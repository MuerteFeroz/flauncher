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

import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flauncher/widgets/fpro/fpro_tokens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Botón de ícono "pro" de Ajustes: fondo y borde en el color de acento,
/// resplandor al enfocar (ver [FProFocusGlow]). Antes este mismo widget
/// estaba duplicado casi letra por letra en tres archivos (header de
/// Secciones, flechas/engranaje de la lista de Secciones, íconos de
/// Aplicaciones) — unificarlo evita que una futura corrección (como el
/// propio resplandor, antes ausente en los tres) tenga que repetirse en
/// cada copia por separado.
class FProIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final bool autofocus;
  final double size;
  final double restOpacity;

  const FProIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color,
    this.autofocus = false,
    this.size = 40,
    this.restOpacity = FProTokens.idleBackgroundOpacityIconButton,
  });

  @override
  State<FProIconButton> createState() => _FProIconButtonState();
}

class _FProIconButtonState extends State<FProIconButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final Color accent = widget.color ?? context.select<SettingsService, Color>((s) => s.highlightColor);
    final bool active = _hasFocus && enabled;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        autofocus: widget.autofocus,
        borderRadius: BorderRadius.circular(FProTokens.radiusChip),
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: accent.withOpacity(0.15),
        onTap: widget.onPressed,
        onFocusChange: (focused) => setState(() => _hasFocus = focused),
        child: AnimatedContainer(
          duration: FProTokens.animationStandard,
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withOpacity(enabled
                ? (active ? FProTokens.activeBackgroundOpacityIconButton : widget.restOpacity)
                : FProTokens.disabledBackgroundOpacityIconButton),
            borderRadius: BorderRadius.circular(FProTokens.radiusChip),
            border: Border.all(color: active ? accent : Colors.transparent, width: FProTokens.borderWidthFocus),
            boxShadow: FProFocusGlow.of(active: active, color: accent),
          ),
          child: Icon(widget.icon, color: enabled ? accent : Colors.white24, size: 20),
        ),
      ),
    );
  }
}
