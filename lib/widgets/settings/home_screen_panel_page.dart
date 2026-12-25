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

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/settings/settings_segmented_tile.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Controles de diseño de la pantalla principal: tamaño de las tarjetas,
/// cantidad de aplicaciones por fila y oscurecimiento del fondo. El tamaño
/// de tarjeta y las apps por fila se aplican en bloque a todas las
/// secciones existentes (de tipo fila y grilla respectivamente); cada
/// sección sigue pudiendo ajustarse de forma individual desde "Secciones".
class HomeScreenPanelPage extends StatelessWidget {
  static const String routeName = "home_screen_panel";

  static const _cardSizeLabels = ["Pequeño", "Mediano", "Grande"];
  static const _cardSizeRowHeights = [80, 110, 150];
  static const _appsPerRowOptions = [4, 5, 6, 7];

  @override
  Widget build(BuildContext context) {
    return Consumer2<SettingsService, AppsService>(
      builder: (context, settingsService, appsService, __) {
        final cardSizeIndex = _closestIndex(_cardSizeRowHeights, settingsService.cardSizeRowHeight);
        final appsPerRowIndex = _appsPerRowOptions.contains(settingsService.appsPerRow)
            ? _appsPerRowOptions.indexOf(settingsService.appsPerRow)
            : _appsPerRowOptions.indexOf(6);

        return Column(
          children: [
            Text("Pantalla de inicio", style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SettingsSegmentedTile(
                      autofocus: true,
                      icon: Symbols.photo_size_select_large_rounded,
                      title: "Tamaño de tarjeta",
                      subtitle: "Alto de las tarjetas en las secciones de tipo fila",
                      options: _cardSizeLabels,
                      selectedIndex: cardSizeIndex,
                      onChanged: (index) {
                        final rowHeight = _cardSizeRowHeights[index];
                        settingsService.setCardSizeRowHeight(rowHeight);
                        appsService.setRowHeightForAllRowCategories(rowHeight);
                      },
                    ),
                    SettingsSegmentedTile(
                      icon: Symbols.grid_view_rounded,
                      title: "Aplicaciones por fila",
                      subtitle: "Columnas en las secciones de tipo grilla",
                      options: _appsPerRowOptions.map((n) => "$n").toList(),
                      selectedIndex: appsPerRowIndex,
                      onChanged: (index) {
                        final columnsCount = _appsPerRowOptions[index];
                        settingsService.setAppsPerRow(columnsCount);
                        appsService.setColumnsCountForAllGridCategories(columnsCount);
                      },
                    ),
                    _DarkeningSliderTile(
                      value: settingsService.backgroundDarkening,
                      onChanged: (value) => settingsService.setBackgroundDarkening(value),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static int _closestIndex(List<int> values, int target) {
    int bestIndex = 0;
    int bestDiff = (values[0] - target).abs();
    for (int i = 1; i < values.length; i++) {
      final diff = (values[i] - target).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIndex = i;
      }
    }
    return bestIndex;
  }
}

/// Tarjeta con slider para el oscurecimiento del fondo (0-100%), con el
/// mismo patrón de los sliders de "Tema de color": solo reacciona a
/// Izquierda/Derecha para no capturar Arriba/Abajo.
class _DarkeningSliderTile extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _DarkeningSliderTile({required this.value, required this.onChanged});

  @override
  State<_DarkeningSliderTile> createState() => _DarkeningSliderTileState();
}

class _DarkeningSliderTileState extends State<_DarkeningSliderTile> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(debugLabel: "backgroundDarkening");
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
      widget.onChanged((widget.value + 5).clamp(0, 100));
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      widget.onChanged((widget.value - 5).clamp(0, 100));
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);
    final bool hasFocus = _focusNode.hasFocus;
    final double fraction = widget.value / 100;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Focus(
        focusNode: _focusNode,
        onKeyEvent: _handleKey,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF151922),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasFocus ? accent : Colors.white.withOpacity(0.07),
              width: hasFocus ? 2 : 1,
            ),
            boxShadow: hasFocus
                ? [BoxShadow(color: accent.withOpacity(0.45), blurRadius: 18, spreadRadius: 1)]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Symbols.brightness_4_rounded, color: accent, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Oscurecimiento del fondo",
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Oscurece el fondo para que resalten más las tarjetas",
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    "${widget.value}%",
                    style: TextStyle(color: hasFocus ? Colors.white : Colors.white70, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 20,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const double thumbSize = 16;
                    final double trackWidth = constraints.maxWidth;
                    final double thumbLeft = (trackWidth * fraction - thumbSize / 2).clamp(0.0, trackWidth - thumbSize);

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
                          decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2)),
                        ),
                        Positioned(
                          left: thumbLeft,
                          child: Container(
                            width: thumbSize,
                            height: thumbSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent,
                              boxShadow: hasFocus
                                  ? [BoxShadow(color: accent.withOpacity(0.7), blurRadius: 8, spreadRadius: 1)]
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
