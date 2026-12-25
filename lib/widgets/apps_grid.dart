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

import 'dart:math';

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/widgets/app_card.dart';
import 'package:flauncher/widgets/category_header.dart';
import 'package:flauncher/widgets/category_position_indicator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app.dart';
import '../models/category.dart';
import '../providers/settings_service.dart';
import 'category_container_common.dart';

class AppsGrid extends StatefulWidget
{
  final Category category;
  final List<App> applications;
  final String? autofocusPackageName;
  final bool isFirstSection;

  AppsGrid({
    Key? key,
    required this.category,
    required this.applications,
    this.autofocusPackageName,
    this.isFirstSection = false,
  }) : super(key: key);

  @override
  State<AppsGrid> createState() => _AppsGridState();
}

class _AppsGridState extends State<AppsGrid> {
  // Mismo indicador de posición que CategoryRow (ver
  // CategoryPositionIndicator): sólo se muestra mientras una tarjeta de
  // esta categoría tiene el foco.
  bool _gridHasFocus = false;
  int _focusedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final bool hasAutofocusTarget =
        widget.autofocusPackageName != null &&
            widget.applications.any((a) => a.packageName == widget.autofocusPackageName);

    Widget categoryContent;
    if (widget.applications.isEmpty) {
      categoryContent = categoryContainerEmptyState(context);
    }
    else {
      categoryContent = Focus(
        canRequestFocus: false,
        onFocusChange: (focused) => setState(() => _gridHasFocus = focused),
        child: GridView.custom(
          primary: false,
          shrinkWrap: true,
          // Sin esto, la tarjeta enfocada que queda en la primera columna o
          // en la última fila se ve con ese lado cortado en línea recta: al
          // enfocarse crece un 15% (ver _scaleTransform en AppCard), y ese
          // excedente cae fuera del viewport del GridView, que por defecto
          // lo recorta.
          clipBehavior: Clip.none,
          gridDelegate: _buildSliverGridDelegate(),
          padding: EdgeInsets.all(16),
          childrenDelegate: SliverChildBuilderDelegate(
            childCount: widget.applications.length,
            findChildIndexCallback: _findChildIndex,
            (context, index) => AppCard(
                key: Key(widget.applications[index].packageName),
                category: widget.category,
                application: widget.applications[index],
                autofocus: hasAutofocusTarget
                    ? widget.applications[index].packageName == widget.autofocusPackageName
                    : (widget.isFirstSection && index == 0),
                onMove: (direction) => _onMove(context, direction, index),
                onMoveEnd: () => _saveOrder(context),
                onFocusChanged: (focused) {
                  if (focused) {
                    setState(() => _focusedIndex = index);
                  }
                },
            )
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
                      visible: _gridHasFocus,
                      focusedIndex: _focusedIndex,
                      total: widget.applications.length,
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
    final currentRow = (index / widget.category.columnsCount).floor();
    final totalRows = ((widget.applications.length - 1) / widget.category.columnsCount).floor();

    int? newIndex;
    switch (direction) {
      case AxisDirection.up:
        if (currentRow > 0) {
          newIndex = index - widget.category.columnsCount;
        }
        break;
      case AxisDirection.right:
        if (index < widget.applications.length - 1) {
          newIndex = index + 1;
        }
        break;
      case AxisDirection.down:
        if (currentRow < totalRows) {
          newIndex = min(index + widget.category.columnsCount, widget.applications.length - 1);
        }
        break;
      case AxisDirection.left:
        if (index > 0) {
          newIndex = index - 1;
        }
        break;
    }
    if (newIndex != null) {
      final appsService = context.read<AppsService>();
      appsService.reorderApplication(widget.category, index, newIndex);
    }
  }

  void _saveOrder(BuildContext context) {
    final appsService = context.read<AppsService>();
    appsService.saveApplicationOrderInCategory(widget.category);
  }

  SliverGridDelegate _buildSliverGridDelegate() => SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.category.columnsCount,
        childAspectRatio: 16 / 9,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      );

}
