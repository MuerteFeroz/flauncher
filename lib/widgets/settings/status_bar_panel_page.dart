/*
 * FLauncher
 * Copyright (C) 2024 Oscar Rojas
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

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:tuple/tuple.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import '../../providers/settings_service.dart';
import 'date_time_format_dialog.dart';
import 'settings_card_tile.dart';

class StatusBarPanelPage extends StatelessWidget {
  static const String routeName = "status_bar_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;
    SettingsService settingsService = Provider.of(context);

    return Column(
        children: [
          Text(localizations.statusBar, style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SettingsSwitchTile(
                    autofocus: true,
                    icon: Symbols.visibility_off_rounded,
                    title: localizations.autoHideAppBar,
                    subtitle: "Ocultar la barra superior cuando no se usa",
                    value: settingsService.autoHideAppBarEnabled,
                    onChanged: (value) => settingsService.setAutoHideAppBarEnabled(value),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        localizations.titleStatusBarSettingsPage,
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SettingsSwitchTile(
                    icon: Symbols.calendar_today_rounded,
                    title: localizations.date,
                    subtitle: "Mostrar la fecha en la barra superior",
                    value: settingsService.showDateInStatusBar,
                    onChanged: (value) => settingsService.setShowDateInStatusBar(value),
                  ),
                  SettingsSwitchTile(
                    icon: Symbols.watch_later_rounded,
                    title: localizations.time,
                    subtitle: "Mostrar la hora en la barra superior",
                    value: settingsService.showTimeInStatusBar,
                    onChanged: (value) => settingsService.setShowTimeInStatusBar(value),
                  ),
                  SettingsNavTile(
                    icon: Symbols.date_range_rounded,
                    title: localizations.dateAndTimeFormat,
                    subtitle: "Formato de la fecha y la hora mostradas",
                    onPressed: () async => await _dateTimeFormatDialog(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
  }

  Future<void> _dateTimeFormatDialog(BuildContext context) async {
    SettingsService service = context.read<SettingsService>();

    final formatTuple = await showDialog<Tuple2<String, String>>(
        context: context,
        builder: (_) => DateTimeFormatDialog(service.dateFormat, service.timeFormat)
    );

    if (formatTuple != null) {
      await service.setDateTimeFormat(formatTuple.item1, formatTuple.item2);
    }
  }
}
