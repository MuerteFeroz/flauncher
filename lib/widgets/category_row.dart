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
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app.dart';
import '../models/category.dart';
import '../providers/settings_service.dart';

class CategoryRow extends StatelessWidget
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
  Widget build(BuildContext context) {
    final bool hasAutofocusTarget =
        autofocusPackageName != null && applications.any((a) => a.packageName == autofocusPackageName);

    Widget categoryContent;
    if (applications.isEmpty) {
      categoryContent = categoryContainerEmptyState(context);
    }
    else {
      categoryContent = SizedBox(
        height: category.rowHeight.toDouble(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Relleno invisible a ambos lados de la fila: sin esto, cuando
            // todas las tarjetas caben en pantalla (no hay desbordamiento),
            // el ListView no tiene rango de scroll y el anclado a la
            // izquierda de AppCard (ensureVisible) no puede mover nada, así
            // que la tarjeta enfocada aparece en su posición natural en vez
            // de quedar fija como el resto de las filas. Este margen le da
            // a cualquier fila, por corta que sea, suficiente rango de
            // scroll para que la primera y la última tarjeta también
            // puedan alcanzar la posición de anclaje.
            //
            // A la izquierda alcanza con un margen chico (solo lo que hace
            // falta para que la primera tarjeta pueda anclarse): si fuera
            // tan grande como el ancho de pantalla, en reposo (sin ninguna
            // tarjeta enfocada todavía, por ejemplo justo después de
            // cambiar la Distribución de una sección en Ajustes) el scroll
            // arranca en 0 y deja TODO el contenido real escondido detrás
            // de ese relleno: la fila se ve completamente vacía hasta que
            // el foco entra en ella y el ensureVisible la desplaza. A la
            // derecha sí hace falta un margen generoso, para que una
            // tarjeta intermedia o la última también puedan desplazarse
            // hasta la posición de anclaje.
            final double leadingEdgePadding = 220;
            final double trailingEdgePadding = constraints.maxWidth;
            return ListView.custom(
              padding: EdgeInsets.fromLTRB(
                  8 + leadingEdgePadding, 8, 8 + trailingEdgePadding, 8),
              scrollDirection: Axis.horizontal,
              // Un cacheExtent generoso evita que, al navegar rápido con el
              // mando, el foco quede "pillado" en una tarjeta: sin esto, las
              // tarjetas fuera de pantalla se construyen de forma perezosa y,
              // si el scroll de desplazamiento (100ms) no llega a tiempo, la
              // próxima tarjeta todavía no existe y la navegación no tiene a
              // dónde moverse.
              cacheExtent: 2000,
              childrenDelegate: SliverChildBuilderDelegate(
                childCount: applications.length,
                findChildIndexCallback: _findChildIndex,
                (context, index) => Padding(
                    key: Key(applications[index].packageName),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: AppCard(
                      category: category,
                      application: applications[index],
                      autofocus: hasAutofocusTarget
                          ? applications[index].packageName == autofocusPackageName
                          : (isFirstSection && index == 0),
                      onMove: (direction) => _onMove(context, direction, index),
                      onMoveEnd: () => _onMoveEnd(context)
                    )
                )
              )
            );
          }
        )
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Selector<SettingsService, bool>(
          selector: (context, service) => service.showCategoryTitles,
          builder: (context, showCategoriesTitle, _) {
            if (showCategoriesTitle) {
              return CategoryHeader(category: category);
            }

            return SizedBox.shrink();
          }
        ),
        categoryContent
      ],
    );
  }

  int _findChildIndex(Key key) =>
      applications.indexWhere((app) => app.packageName == (key as ValueKey<String>).value);

  void _onMove(BuildContext context, AxisDirection direction, int index) {
    int newIndex = 0;

    if (direction == AxisDirection.right && index < applications.length - 1) {
      newIndex = index + 1;
    } else if (direction == AxisDirection.left && index > 0) {
      newIndex = index - 1;
    } else {
      return;
    }

    final appsService = context.read<AppsService>();
    appsService.reorderApplication(category, index, newIndex);
  }

  void _onMoveEnd(BuildContext context) {
    final appsService = context.read<AppsService>();
    appsService.saveApplicationOrderInCategory(category);
  }
}
