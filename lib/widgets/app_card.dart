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

import 'dart:async';

import 'package:flauncher/app_image_type.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/focused_app_notifier.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/application_info_panel.dart';
import 'package:flauncher/widgets/category_header.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tuple/tuple.dart';

import '../models/app.dart';
import '../models/category.dart';

const _validationKeys = [LogicalKeyboardKey.select, LogicalKeyboardKey.enter, LogicalKeyboardKey.gameButtonA];

// Margen que CategoryRow deja libre antes de la primera tarjeta (y que el
// anclado de foco respeta, más abajo en este archivo). Al enfocarse, una
// tarjeta crece un 15% (ver _scaleTransform): con un margen de solo 8px ese
// crecimiento se sale de la pantalla por la izquierda y la tarjeta queda
// con ese lado cortado en línea recta, en vez de con su borde redondeado.
// Este valor debe ser mayor al excedente máximo posible: con la altura de
// fila más alta (150, ver home_screen_panel_page.dart), una tarjeta 16:9
// mide ~267px de ancho, y el 15% de eso son ~20px de excedente por lado.
const double kCategoryEdgeMargin = 36;

class AppCard extends StatefulWidget
{
  final App application;
  final Category category;
  final bool autofocus;
  final void Function(AxisDirection) onMove;
  final VoidCallback onMoveEnd;
  final ValueChanged<bool>? onFocusChanged;

  const AppCard({
    super.key,
    required this.application,
    required this.category,
    required this.autofocus,
    required this.onMove,
    required this.onMoveEnd,
    this.onFocusChanged,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> with AutomaticKeepAliveClientMixin {
  bool _moving = false;

  @override
  bool get wantKeepAlive => true;

  late Future<Tuple2<AppImageType, ImageProvider>> _appImageLoadFuture;

  @override
  void initState() {
    super.initState();

    FocusManager.instance.addHighlightModeListener(_focusHighlightModeChanged);
    _appImageLoadFuture = _loadAppBannerOrIcon(Provider.of<AppsService>(context, listen: false));
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_focusHighlightModeChanged);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return FocusKeyboardListener(
      onPressed: (key) => _onPressed(context, key),
      onLongPress: (key) => _onLongPress(context, key),
      builder: (context) {
        final bool shouldHighlight = _shouldHighlight(context);
        final Color themeAccent = context.select<SettingsService, Color>((s) => s.highlightColor);
        final Color accent = CategoryHeader.accentFor(widget.category, themeAccent: themeAccent);
        // El borde (ver más abajo) depende de esta preferencia; el halo, no:
        // así, aunque el usuario la apague, el foco nunca deja de ser visible
        // (lo único que se pierde es el borde, no el resplandor de color).
        final bool highlightAnimationEnabled = context.select<SettingsService, bool>((s) => s.appHighlightAnimationEnabled);
        final bool showFocusBorder = highlightAnimationEnabled && shouldHighlight;

        // Aísla el repintado de cada tarjeta: sin esto, el sombreado/
        // resplandor de foco de una tarjeta (que cambia en cada frame de su
        // animación de escala, ~170ms) hacía que el motor de render
        // volviera a rasterizar también las tarjetas vecinas de la misma
        // fila. Medido con DevTools (Performance → Frame Analysis) en el
        // dispositivo real: navegar con el mando entre tarjetas costaba
        // ~30ms de Raster por frame, por encima del presupuesto de 16ms a
        // 60fps, aun con el Build de la tarjeta en ~5ms.
        return RepaintBoundary(
          child: AspectRatio(
          aspectRatio: 16 / 9,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            curve: Curves.easeOut,
            transformAlignment: Alignment.center,
            transform: _scaleTransform(context),
            // Único punto donde se pinta el foco: el halo se proyecta hacia
            // afuera (boxShadow) y el borde queda sobre el borde exacto de
            // este Container, es decir, afuera del Material/imagen de más
            // abajo (que vive detrás del Padding de 2px). Antes había un
            // segundo borde+boxShadow pintado dentro del Stack, encima de la
            // imagen: ese boxShadow interior quedaba recortado sin uso por el
            // clip del Material (puro cómputo desperdiciado) y el borde sí se
            // veía, pero tapando 2px del arte original de la app en vez de
            // enmarcarla desde afuera.
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: showFocusBorder ? Colors.white : Colors.transparent, width: 2),
              boxShadow: FProFocusGlow.of(active: shouldHighlight, color: accent, blurRadius: 18, spreadRadius: 1, opacity: 0.4),
            ),
            child: Padding(
              // Hueco constante para el borde de foco: así la imagen nunca
              // cambia de tamaño al enfocar/desenfocar (el padding está
              // siempre, el borde solo cambia de color).
              padding: const EdgeInsets.all(2),
              child: Material(
                borderRadius: BorderRadius.circular(6),
                clipBehavior: Clip.antiAlias,
                elevation: shouldHighlight ? 16 : 0,
                shadowColor: Colors.black,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    InkWell(
                      autofocus: widget.autofocus,
                      focusColor: Colors.transparent,
                      child: _appImage(),
                      onTap: () => _onPressed(context, LogicalKeyboardKey.enter),
                      onLongPress: () => _onLongPress(context, LogicalKeyboardKey.enter),
                      onFocusChange: (focused) {
                        widget.onFocusChanged?.call(focused);
                        if (focused) {
                          // Se pospone un frame: justo al cambiar el foco, el
                          // ListView puede no haber terminado de calcular su
                          // extensión real de scroll (sobre todo en el
                          // autofocus inicial al abrir la app), y el cálculo
                          // de hacia dónde desplazarse sale mal, quedando sin
                          // anclar a la izquierda.
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (context.mounted) {
                              _ensureVisibleLeftAnchored(context);
                            }
                          });
                          context.read<FocusedAppNotifier>().show(widget.application, widget.category.name, accent);
                          context.read<SettingsService>().setLastFocusedAppPackageNameSilently(widget.application.packageName);
                        }
                      },

                    ),
                    if (_moving) ..._arrows(),
                    IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        opacity: shouldHighlight ? 0 : 0.10,
                        child: Container(color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ),
        );
      },
    );
  }

  Future<Tuple2<AppImageType, ImageProvider>> _loadAppBannerOrIcon(AppsService service) async {
    Uint8List bytes = Uint8List(0);

    bytes = await service.getAppBanner(widget.application.packageName);
    AppImageType type = AppImageType.Banner;

    if (bytes.isEmpty) {
      type = AppImageType.Icon;
      bytes = await service.getAppIcon(widget.application.packageName);
    }

    return Tuple2(type, MemoryImage(bytes));
  }

  Widget _appImage()
  {
    App app = widget.application;

    return FutureBuilder(
      future: _appImageLoadFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          Tuple2<AppImageType, ImageProvider> tuple = snapshot.data!;

          if (tuple.item1 == AppImageType.Banner) {
            return Ink.image(image: tuple.item2, fit: BoxFit.cover);
          }
          else {
            final Color themeAccent = context.select<SettingsService, Color>((s) => s.highlightColor);
            final Color accent = CategoryHeader.accentFor(widget.category, themeAccent: themeAccent);

            return Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(accent, Colors.black, 0.35)!,
                    Color.lerp(accent, Colors.black, 0.75)!,
                  ],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: FractionallySizedBox(
                      widthFactor: 0.42,
                      heightFactor: 0.42,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 4))],
                        ),
                        child: Image(image: tuple.item2, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withOpacity(0.75)],
                        ),
                      ),
                      child: Text(
                        app.name,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        }
        else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: Text(
                app.name,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
              )
            ),
          );
        }
        else {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(height: 0, width: 16),
                  Text(AppLocalizations.of(context)!.loading)
                ],
              ),
            ),
          );
        }
      }
    );
  }

  void _focusHighlightModeChanged(FocusHighlightMode mode)
  {
    setState(() { });
  }

  /// Igual que [Scrollable.ensureVisible], pero usando una alineación
  /// distinta por scrollable según su eje: horizontal (la fila de
  /// aplicaciones) ancla la tarjeta enfocada al mismo borde izquierdo en el
  /// que arranca la fila en reposo (ver [_leadingEdgePadding] en
  /// CategoryRow); si no coincidieran, mover el foco verticalmente entre
  /// categorías (que usa el algoritmo de foco espacial de Flutter, el más
  /// cercano en línea recta) podría no caer en la primera tarjeta de la fila
  /// de destino, sino en la que quede geométricamente más cerca de donde
  /// había quedado anclada la tarjeta de origen. Vertical (la página, o la
  /// grilla cuando la categoría usa distribución en cuadrícula) mantiene el
  /// 0.5 original, necesario para que el título de la categoría no quede
  /// tapado al bajar desde la barra superior.
  ///
  /// No se puede usar [Scrollable.ensureVisible] directamente porque solo
  /// admite una alineación para todos los scrollables anidados, y tampoco
  /// alcanza con buscar "el" scrollable vertical con [Scrollable.maybeOf]:
  /// en una categoría en cuadrícula hay dos (el del propio GridView y el de
  /// la página), y el primero que se encuentre no es necesariamente el que
  /// hay que mover.
  static void _ensureVisibleLeftAnchored(BuildContext context) {
    RenderObject? targetRenderObject;
    BuildContext current = context;
    ScrollableState? scrollable = Scrollable.maybeOf(current);

    while (scrollable != null) {
      final bool isHorizontal = axisDirectionToAxis(scrollable.axisDirection) == Axis.horizontal;
      final RenderObject object = current.findRenderObject()!;

      // alignment es una fracción del ancho visible del scrollable, no un
      // valor en píxeles: para dejar siempre el mismo margen en píxeles
      // (kCategoryEdgeMargin) sin importar el tamaño de la pantalla, hay
      // que convertirlo dividiendo por esa extensión.
      final double horizontalAlignment =
          kCategoryEdgeMargin / scrollable.position.viewportDimension;

      scrollable.position.ensureVisible(
        object,
        alignment: isHorizontal ? horizontalAlignment : 0.5,
        curve: Curves.easeInOut,
        duration: Duration(milliseconds: isHorizontal ? 220 : 100),
        targetRenderObject: targetRenderObject,
      );

      targetRenderObject ??= context.findRenderObject();
      current = scrollable.context;
      scrollable = Scrollable.maybeOf(current);
    }
  }

  bool _shouldHighlight(BuildContext context)
  {
    return FocusManager.instance.highlightMode == FocusHighlightMode.traditional && Focus.of(context).hasFocus;
  }

  Matrix4 _scaleTransform(BuildContext context) {
    double scale = 1.0;
    if (!_moving && _shouldHighlight(context)) {
      scale = 1.15;
    }
    return Matrix4.diagonal3Values(scale, scale, 1.0);
  }

  List<Widget> _arrows() => [
      _arrow(Alignment.centerLeft, Symbols.keyboard_arrow_left_rounded, () {
        widget.onMove(AxisDirection.left);
      }),
      _arrow(Alignment.topCenter, Symbols.keyboard_arrow_up_rounded, () {
        widget.onMove(AxisDirection.up);
      }),
      _arrow(Alignment.bottomCenter, Symbols.keyboard_arrow_down_rounded, () {
        widget.onMove(AxisDirection.down);
      }),
      _arrow(Alignment.centerRight, Symbols.keyboard_arrow_right_rounded, () {
        widget.onMove(AxisDirection.right);
      })
  ];

  Widget _arrow(Alignment alignment, IconData icon, VoidCallback onTap) =>
      Align(
        alignment: alignment,
        child: Ink(
          decoration: ShapeDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.8),
            shape: CircleBorder()
          ),
          child: SizedBox(
            height: 36,
            width: 36,
            child: IconButton(
              icon: Icon(icon, size: 24),
              onPressed: onTap,
              padding: EdgeInsets.all(0)
            )
          )
        )
      );

  KeyEventResult _onPressed(BuildContext context, LogicalKeyboardKey? key) {
    if (_moving) {
      WidgetsBinding.instance.addPostFrameCallback((_) => Scrollable.ensureVisible(context,
          alignment: 0.1, duration: const Duration(milliseconds: 100), curve: Curves.easeInOut));
      if (key == LogicalKeyboardKey.arrowLeft) {
        widget.onMove(AxisDirection.left);
      } else if (key == LogicalKeyboardKey.arrowUp) {
        widget.onMove(AxisDirection.up);
      } else if (key == LogicalKeyboardKey.arrowRight) {
        widget.onMove(AxisDirection.right);
      } else if (key == LogicalKeyboardKey.arrowDown) {
        widget.onMove(AxisDirection.down);
      } else if (_validationKeys.contains(key) || key == LogicalKeyboardKey.escape) {
        setState(() => _moving = false);
        widget.onMoveEnd();
      } else {
        return KeyEventResult.ignored;
      }

      return KeyEventResult.handled;
    } else if (_validationKeys.contains(key)) {
      context.read<AppsService>().launchApp(widget.application);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _onLongPress(BuildContext context, LogicalKeyboardKey? key) {
    if (!_moving && (key == null || longPressableKeys.contains(key))) {
      _showPanel(context);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _showPanel(BuildContext context) async {
    final result = await showDialog<ApplicationInfoPanelResult>(
      context: context,
      builder: (context) => ApplicationInfoPanel(
        category: widget.category,
        application: widget.application,
      ),
    );
    if (result == ApplicationInfoPanelResult.reorderApp) {
      setState(() => _moving = true);
    }
  }
}
