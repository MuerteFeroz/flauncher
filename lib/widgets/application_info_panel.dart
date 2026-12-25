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

import 'package:flauncher/database.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/widgets/right_panel_dialog.dart';
import 'package:flauncher/widgets/settings/settings_card_tile.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import '../models/app.dart';
import '../models/category.dart';

class ApplicationInfoPanel extends StatelessWidget
{
  final Category? category;
  final App application;
  final ImageProvider? applicationIcon;

  const ApplicationInfoPanel({
    required this.category,
    required this.application,
    this.applicationIcon
  });

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return RightPanelDialog(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (applicationIcon != null)
                  Image(image: applicationIcon!, width: 50)
                else
                  const Icon(Symbols.image_not_supported_rounded),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    application.name,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              application.packageName,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              "v${application.version}",
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                 children: [
                   SettingsNavTile(
                     autofocus: true,
                     icon: Symbols.open_in_new_rounded,
                     title: localizations.open,
                     onPressed: () async {
                       await context.read<AppsService>().launchApp(application);
                       Navigator.of(context).pop(ApplicationInfoPanelResult.none);
                     },
                   ),
                   if (category?.sort == CategorySort.manual)
                     SettingsNavTile(
                       icon: Symbols.open_with_rounded,
                       title: localizations.reorder,
                       onPressed: () => Navigator.of(context).pop(ApplicationInfoPanelResult.reorderApp),
                     ),
                   SettingsNavTile(
                     icon: application.hidden ? Symbols.visibility_rounded : Symbols.visibility_off_rounded,
                     title: application.hidden ? localizations.show : localizations.hide,
                     onPressed: () async {
                       if (application.hidden) {
                         await context.read<AppsService>().showApplication(application);
                       } else {
                         await context.read<AppsService>().hideApplication(application);
                       }
                       Navigator.of(context).pop(ApplicationInfoPanelResult.none);
                     },
                   ),
                   if (category != null)
                     SettingsNavTile(
                       icon: Symbols.delete_sweep_rounded,
                       title: localizations.removeFrom(category!.name),
                       onPressed: () async {
                         await context.read<AppsService>().removeFromCategory(application, category!);
                         Navigator.of(context).pop(ApplicationInfoPanelResult.none);
                       },
                     ),
                   const Divider(),
                   SettingsNavTile(
                     icon: Symbols.info_rounded,
                     title: localizations.appInfo,
                     onPressed: () => context.read<AppsService>().openAppInfo(application),
                   ),
                   SettingsNavTile(
                     icon: Symbols.delete_rounded,
                     title: localizations.uninstall,
                     onPressed: () async {
                       await context.read<AppsService>().uninstallApp(application);
                       Navigator.of(context).pop(ApplicationInfoPanelResult.none);
                     },
                   )
                 ]
                )
              )
            )
          ]
        )
      );
  }
}

enum ApplicationInfoPanelResult { none, reorderApp }
