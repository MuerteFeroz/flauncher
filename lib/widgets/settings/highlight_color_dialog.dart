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
import 'package:flauncher/custom_traversal_policy.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Diálogo de "Tema de color": aplica cada cambio en vivo (paleta o
/// personalizado) para que se vea el resultado de inmediato en vez de
/// elegir "a ciegas", y permite elegir cualquier color vía Tono/Saturación/Brillo.
class HighlightColorDialog extends StatefulWidget {
  const HighlightColorDialog({super.key});

  @override
  State<HighlightColorDialog> createState() => _HighlightColorDialogState();
}

class _HighlightColorDialogState extends State<HighlightColorDialog> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(context.read<SettingsService>().highlightColor);
  }

  void _apply(Color color) {
    setState(() => _hsv = HSVColor.fromColor(color));
    context.read<SettingsService>().setHighlightColorValue(color.value);
  }

  void _applyAutomatic() {
    setState(() => _hsv = HSVColor.fromColor(FLauncherColors.amber));
    context.read<SettingsService>().setHighlightColorValue(null);
  }

  void _applyHsv(HSVColor hsv) {
    setState(() => _hsv = hsv);
    context.read<SettingsService>().setHighlightColorValue(hsv.toColor().value);
  }

  @override
  Widget build(BuildContext context) {
    final int? current = context.select<SettingsService, int?>((s) => s.highlightColorValue);
    final Color previewColor = _hsv.toColor();

    return FocusTraversalGroup(
      policy: RowByRowTraversalPolicy(),
      child: SimpleDialog(
      title: const Text("Tema de color"),
      children: [
        SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Define el color de resaltado y los colores por defecto de "
            "las secciones, para que se vean coordinados. Los cambios se "
            "aplican al instante.",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: previewColor,
                  border: Border.all(color: Colors.white24, width: 2),
                  boxShadow: [BoxShadow(color: previewColor.withOpacity(0.6), blurRadius: 14, spreadRadius: 1)],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "Vista previa en vivo",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _ColorSwatch(
                color: null,
                selected: current == null,
                autofocus: true,
                onTap: _applyAutomatic,
              ),
              for (final color in FLauncherColors.accentPalette)
                _ColorSwatch(
                  color: color,
                  selected: color.value == current,
                  onTap: () => _apply(color),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Personalizado",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        _TvSliderRow(
          label: "Tono",
          value: _hsv.hue,
          min: 0,
          max: 360,
          step: 8,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withHue(value)),
        ),
        _TvSliderRow(
          label: "Saturación",
          value: _hsv.saturation,
          min: 0,
          max: 1,
          step: 0.04,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withSaturation(value)),
        ),
        _TvSliderRow(
          label: "Brillo",
          value: _hsv.value,
          min: 0,
          max: 1,
          step: 0.04,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withValue(value)),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cerrar"),
            ),
          ),
        ),
            ],
          ),
        ),
      ],
      ),
    );
  }
}

/// Círculo de color de la paleta, con anillo de selección (blanco + check)
/// y resplandor propio al enfocarlo con el mando, para que se note bien
/// dónde está el foco mientras se navega con flechas.
class _ColorSwatch extends StatefulWidget {
  final Color? color;
  final bool selected;
  final bool autofocus;
  final VoidCallback onTap;

  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
    this.autofocus = false,
  });

  @override
  State<_ColorSwatch> createState() => _ColorSwatchState();
}

class _ColorSwatchState extends State<_ColorSwatch> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color displayColor = widget.color ?? FLauncherColors.amber;

    return InkWell(
      autofocus: widget.autofocus,
      borderRadius: BorderRadius.circular(24),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: widget.onTap,
      onFocusChange: (focused) => setState(() => _hasFocus = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: displayColor,
          border: Border.all(
            color: widget.selected
                ? Colors.white
                : (_hasFocus ? Colors.white : Colors.transparent),
            width: widget.selected ? 3 : 2,
          ),
          boxShadow: _hasFocus
              ? [BoxShadow(color: displayColor.withOpacity(0.85), blurRadius: 16, spreadRadius: 2)]
              : null,
        ),
        child: widget.color == null
            ? const Icon(Symbols.auto_awesome_rounded, size: 16, color: Colors.black)
            : widget.selected
                ? const Icon(Symbols.check_rounded, size: 18, color: Colors.white)
                : null,
      ),
    );
  }
}

/// Fila de slider (Tono/Saturación/Brillo) a medida: el `Slider` de Material
/// captura también Arriba/Abajo para subir/bajar el valor, lo que impedía
/// salir de él con el mando. Este control solo reacciona a Izquierda/Derecha
/// y deja que Arriba/Abajo naveguen normalmente a la fila siguiente/anterior,
/// además de mostrar un marco bien visible en el color elegido al enfocarlo.
class _TvSliderRow extends StatefulWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final Color color;
  final ValueChanged<double> onChanged;

  const _TvSliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.color,
    required this.onChanged,
  });

  @override
  State<_TvSliderRow> createState() => _TvSliderRowState();
}

class _TvSliderRowState extends State<_TvSliderRow> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(debugLabel: "colorSlider-${widget.label}");
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      widget.onChanged((widget.value + widget.step).clamp(widget.min, widget.max));
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      widget.onChanged((widget.value - widget.step).clamp(widget.min, widget.max));
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final bool hasFocus = _focusNode.hasFocus;
    final double fraction = ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Focus(
        focusNode: _focusNode,
        onKeyEvent: _handleKey,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: hasFocus ? widget.color : Colors.transparent, width: 2),
            color: hasFocus ? Colors.white.withOpacity(0.06) : Colors.transparent,
            boxShadow: hasFocus
                ? [BoxShadow(color: widget.color.withOpacity(0.45), blurRadius: 14, spreadRadius: 1)]
                : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: hasFocus ? Colors.white : Colors.white70,
                    fontSize: 13,
                    fontWeight: hasFocus ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
              ),
              Expanded(
                child: SizedBox(
                  height: 24,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const double thumbSize = 18;
                      final double trackWidth = constraints.maxWidth;
                      final double thumbLeft =
                          (trackWidth * fraction - thumbSize / 2).clamp(0.0, trackWidth - thumbSize);

                      return Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 4,
                            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                          ),
                          Container(
                            height: 4,
                            width: trackWidth * fraction,
                            decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(2)),
                          ),
                          Positioned(
                            left: thumbLeft,
                            child: Container(
                              width: thumbSize,
                              height: thumbSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.color,
                                boxShadow: hasFocus
                                    ? [BoxShadow(color: widget.color.withOpacity(0.7), blurRadius: 8, spreadRadius: 1)]
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
