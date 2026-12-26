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
import 'package:flauncher/widgets/fpro/fpro_color_swatch.dart';
import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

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
    final AppLocalizations localizations = AppLocalizations.of(context)!;

    return FocusTraversalGroup(
      policy: RowByRowTraversalPolicy(),
      child: SimpleDialog(
      title: Text(localizations.themeColorTitle),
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
            localizations.highlightColorDialogDescription,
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
                  localizations.livePreview,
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
              FProColorSwatch(
                color: null,
                displayColor: FLauncherColors.amber,
                selected: current == null,
                autofocus: true,
                glowBlurRadius: 16,
                autoIconColor: Colors.black,
                onTap: _applyAutomatic,
              ),
              for (final color in FLauncherColors.accentPalette)
                FProColorSwatch(
                  color: color,
                  displayColor: color,
                  selected: color.value == current,
                  glowBlurRadius: 16,
                  onTap: () => _apply(color),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            localizations.customColorLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        _TvSliderRow(
          label: localizations.hue,
          value: _hsv.hue,
          min: 0,
          max: 360,
          step: 8,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withHue(value)),
        ),
        _TvSliderRow(
          label: localizations.saturation,
          value: _hsv.saturation,
          min: 0,
          max: 1,
          step: 0.04,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withSaturation(value)),
        ),
        _TvSliderRow(
          label: localizations.brightness,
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
              child: Text(localizations.close),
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
            boxShadow: FProFocusGlow.of(active: hasFocus, color: widget.color),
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
                                boxShadow: FProFocusGlow.of(active: hasFocus, color: widget.color, blurRadius: 8, opacity: 0.7),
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
