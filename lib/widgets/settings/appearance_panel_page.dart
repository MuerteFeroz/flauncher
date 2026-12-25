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
import 'package:flauncher/widgets/settings/highlight_color_dialog.dart';
import 'package:flauncher/widgets/settings/settings_card_tile.dart';
import 'package:flauncher/widgets/settings/wallpaper_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

/// Agrupa todo lo relacionado con el aspecto visual del launcher (fondo,
/// color de resaltado y títulos de categoría), que antes vivía suelto en
/// la lista principal de Ajustes.
class AppearancePanelPage extends StatelessWidget {
  static const String routeName = "appearance_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Consumer<SettingsService>(
      builder: (context, settingsService, __) => Column(
        children: [
          Text("Apariencia", style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SettingsNavTile(
                    autofocus: true,
                    icon: Symbols.wallpaper_rounded,
                    title: localizations.wallpaper,
                    subtitle: "Elegir el fondo de pantalla del launcher",
                    onPressed: () => Navigator.of(context).pushNamed(WallpaperPanelPage.routeName),
                  ),
                  SettingsNavTile(
                    icon: Symbols.palette_rounded,
                    title: "Tema de color",
                    subtitle: "Color de resaltado y de las secciones por defecto",
                    onPressed: () async => await showDialog<void>(
                      context: context,
                      builder: (context) => const HighlightColorDialog(),
                    ),
                  ),
                  SettingsSwitchTile(
                    icon: Symbols.abc_rounded,
                    title: localizations.showCategoryTitles,
                    subtitle: "Mostrar el nombre de cada sección en la pantalla principal",
                    value: settingsService.showCategoryTitles,
                    onChanged: (value) => settingsService.setShowCategoryTitles(value),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
