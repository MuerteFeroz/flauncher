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
import 'package:flauncher/widgets/settings/settings_card_tile.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import '../models/app.dart';
import '../models/category.dart';

class AddToCategoryDialog extends StatelessWidget {
  final App selectedApplication;

  AddToCategoryDialog(this.selectedApplication);

  @override
  Widget build(BuildContext context) => Selector<AppsService, List<Category>>(
        selector: (_, appsService) => appsService.categories
            .where((category) => !category.applications.any((application) => application.packageName == selectedApplication.packageName))
            .toList(),
        builder: (context, categories, _) {
          AppLocalizations localizations = AppLocalizations.of(context)!;

          return SimpleDialog(
          title: Text(localizations.withEllipsisAddTo),
          contentPadding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < categories.length; i++)
                    SettingsNavTile(
                      autofocus: i == 0,
                      icon: Symbols.add_box_rounded,
                      title: categories[i].name,
                      onPressed: () async {
                        await context.read<AppsService>().addToCategory(selectedApplication, categories[i]);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        );
        },
      );
}
