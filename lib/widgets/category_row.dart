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
import 'package:flauncher/widgets/app_card.dart';
import 'package:flauncher/widgets/category_container_common.dart';
import 'package:flauncher/widgets/category_header.dart';
import 'package:flauncher/widgets/category_position_indicator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app.dart';
import '../models/category.dart';
import '../providers/settings_service.dart';

// Relleno invisible a la izquierda de la fila: sin esto, cuando todas las
// tarjetas caben en pantalla (no hay desbordamiento), el ListView no tiene
// rango de scroll y el anclado a la izquierda de AppCard (ensureVisible) no
// puede mover nada, así que la tarjeta enfocada aparece en su posición
// natural en vez de quedar fija como el resto de las filas. Este margen le
// da a cualquier fila, por corta que sea, suficiente rango de scroll para
// que la primera tarjeta también pueda alcanzar la posición de anclaje.
const double _leadingEdgePadding = 220;

class CategoryRow extends StatefulWidget
{
  final Category category;
  final List<App> applications;
  final String? autofocusPackageName;
  final bool isFirstSection;

  CategoryRow({
    Key? key,
    required this.category,
    required this.applications,
    this.autofocusPackageName,
    this.isFirstSection = false,
  }) : super(key: key);

  @override
  State<CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<CategoryRow> {
  // Arranca el scroll ya corrido más allá del relleno invisible: así, en
  // reposo (antes de que cualquier tarjeta reciba foco), la primera tarjeta
  // aparece pegada al mismo margen izquierdo que el título de la categoría,
  // en vez de dejar ese relleno a la vista como un hueco vacío. Al enfocar
  // la primera tarjeta, el anclado de AppCard la desplaza un poco más hacia
  // el punto de anclaje habitual, igual que con cualquier otra tarjeta.
  late final ScrollController _scrollController =
      ScrollController(initialScrollOffset: 8 + _leadingEdgePadding);

  // Sólo se muestran mientras una tarjeta de esta fila tiene el foco: no
  // tiene sentido mostrar "hay más aplicaciones" de forma permanente en una
  // fila a la que el usuario ni siquiera está mirando.
  bool _rowHasFocus = false;
  int _focusedIndex = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasAutofocusTarget = widget.autofocusPackageName != null &&
        widget.applications.any((a) => a.packageName == widget.autofocusPackageName);

    Widget categoryContent;
    if (widget.applications.isEmpty) {
      categoryContent = categoryContainerEmptyState(context);
    }
    else {
      categoryContent = Focus(
        canRequestFocus: false,
        onFocusChange: (focused) => setState(() => _rowHasFocus = focused),
        child: SizedBox(
          height: widget.category.rowHeight.toDouble(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A la derecha hace falta un margen generoso, para que una
              // tarjeta intermedia o la última también puedan desplazarse
              // hasta la posición de anclaje.
              final double trailingEdgePadding = constraints.maxWidth;
              return ListView.custom(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(
                        8 + _leadingEdgePadding, 8, 8 + trailingEdgePadding, 8),
                    scrollDirection: Axis.horizontal,
                    // Sin esto, la tarjeta enfocada que queda pegada al borde
                    // izquierdo de la fila (la primera, al anclarse ahí) se ve
                    // con el lado izquierdo cortado en línea recta: al enfocarse
                    // crece un 15% (ver _scaleTransform en AppCard), y ese
                    // excedente cae fuera del viewport del ListView, que por
                    // defecto lo recorta.
                    clipBehavior: Clip.none,
                    // Un cacheExtent generoso evita que, al navegar rápido con el
                    // mando, el foco quede "pillado" en una tarjeta: sin esto, las
                    // tarjetas fuera de pantalla se construyen de forma perezosa y,
                    // si el scroll de desplazamiento (100ms) no llega a tiempo, la
                    // próxima tarjeta todavía no existe y la navegación no tiene a
                    // dónde moverse.
                    cacheExtent: 2000,
                    childrenDelegate: SliverChildBuilderDelegate(
                      childCount: widget.applications.length,
                      findChildIndexCallback: _findChildIndex,
                      (context, index) => Padding(
                          key: Key(widget.applications[index].packageName),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: AppCard(
                            category: widget.category,
                            application: widget.applications[index],
                            autofocus: hasAutofocusTarget
                                ? widget.applications[index].packageName == widget.autofocusPackageName
                                : (widget.isFirstSection && index == 0),
                            onMove: (direction) => _onMove(context, direction, index),
                            onMoveEnd: () => _onMoveEnd(context),
                            onFocusChanged: (focused) {
                              if (focused) {
                                setState(() => _focusedIndex = index);
                              }
                            },
                          )
                      )
                    )
                  );
            }
          )
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Selector<SettingsService, bool>(
          selector: (context, service) => service.showCategoryTitles,
          builder: (context, showCategoriesTitle, _) {
            if (showCategoriesTitle) {
              return Row(
                children: [
                  Expanded(child: CategoryHeader(category: widget.category)),
                  if (widget.applications.isNotEmpty)
                    CategoryPositionIndicator(
                      visible: _rowHasFocus,
                      focusedIndex: _focusedIndex,
                      total: widget.applications.length,
                      canGoBack: _focusedIndex > 0,
                      canGoForward: _focusedIndex < widget.applications.length - 1,
                    ),
                ],
              );
            }

            return SizedBox.shrink();
          }
        ),
        categoryContent
      ],
    );
  }

  int _findChildIndex(Key key) =>
      widget.applications.indexWhere((app) => app.packageName == (key as ValueKey<String>).value);

  void _onMove(BuildContext context, AxisDirection direction, int index) {
    int newIndex = 0;

    if (direction == AxisDirection.right && index < widget.applications.length - 1) {
      newIndex = index + 1;
    } else if (direction == AxisDirection.left && index > 0) {
      newIndex = index - 1;
    } else {
      return;
    }

    final appsService = context.read<AppsService>();
    appsService.reorderApplication(widget.category, index, newIndex);
  }

  void _onMoveEnd(BuildContext context) {
    final appsService = context.read<AppsService>();
    appsService.saveApplicationOrderInCategory(widget.category);
  }
}
