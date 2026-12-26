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
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flauncher/widgets/settings/appearance_panel_page.dart';
import 'package:flauncher/widgets/settings/applications_panel_page.dart';
import 'package:flauncher/widgets/settings/launcher_sections_panel_page.dart';
import 'package:flauncher/widgets/settings/flauncher_about_dialog.dart';
import 'package:flauncher/widgets/settings/home_screen_panel_page.dart';
import 'package:flauncher/widgets/settings/remote_control_panel_page.dart';
import 'package:flauncher/widgets/settings/settings_section_header.dart';
import 'package:flauncher/widgets/settings/status_bar_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import 'settings_card_tile.dart';

/// Lista principal de Ajustes, agrupada por tema (personalización del
/// launcher vs. sistema/mando) en vez de una lista plana con todas las
/// opciones sueltas, para que sea más fácil de recorrer con el mando.
class SettingsPanelPage extends StatelessWidget {
  static const String routeName = "settings_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Column(
      children: [
        Text(localizations.settings, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Divider(color: Colors.white.withOpacity(0.08), thickness: 1, height: 1),
        const SizedBox(height: 4),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SettingsSectionHeader(localizations.personalizationSectionHeader),
                EnsureVisible(
                  alignment: 0.5,
                  child: SettingsNavTile(
                    autofocus: true,
                    icon: Symbols.apps_rounded,
                    title: localizations.applications,
                    subtitle: localizations.applicationsSubtitle,
                    onPressed: () => Navigator.of(context).pushNamed(ApplicationsPanelPage.routeName),
                  ),
                ),
                SettingsNavTile(
                  icon: Symbols.category_rounded,
                  title: localizations.launcherSections,
                  subtitle: localizations.launcherSectionsSubtitle,
                  onPressed: () => Navigator.of(context).pushNamed(LauncherSectionsPanelPage.routeName),
                ),
                SettingsNavTile(
                  icon: Symbols.palette_rounded,
                  title: localizations.appearancePanelTitle,
                  subtitle: localizations.appearancePanelSubtitle,
                  onPressed: () => Navigator.of(context).pushNamed(AppearancePanelPage.routeName),
                ),
                SettingsNavTile(
                  icon: Symbols.tips_and_updates_rounded,
                  title: localizations.statusBar,
                  subtitle: localizations.statusBarSubtitle,
                  onPressed: () => Navigator.of(context).pushNamed(StatusBarPanelPage.routeName),
                ),
                SettingsNavTile(
                  icon: Symbols.dashboard_customize_rounded,
                  title: localizations.homeScreenPanelTitle,
                  subtitle: localizations.homeScreenPanelSubtitle,
                  onPressed: () => Navigator.of(context).pushNamed(HomeScreenPanelPage.routeName),
                ),
                SettingsSectionHeader(localizations.systemSectionHeader),
                SettingsNavTile(
                  icon: Symbols.videogame_asset_rounded,
                  title: localizations.remoteControlPanelTitle,
                  subtitle: localizations.remoteControlPanelSubtitle,
                  onPressed: () => Navigator.of(context).pushNamed(RemoteControlPanelPage.routeName),
                ),
                SettingsNavTile(
                  icon: Symbols.settings_rounded,
                  title: localizations.systemSettings,
                  subtitle: localizations.systemSettingsSubtitle,
                  onPressed: () => context.read<AppsService>().openSettings(),
                ),
                SettingsNavTile(
                  icon: Symbols.info_rounded,
                  title: localizations.aboutFlauncher,
                  subtitle: localizations.aboutFlauncherSubtitle,
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snapshot) => snapshot.connectionState == ConnectionState.done
                          ? FLauncherAboutDialog(packageInfo: snapshot.data!)
                          : Container(),
                    )
                  )
                ),
                const SizedBox(height: 8),
              ]
            )
          )
        )
      ]
    );
  }
}
