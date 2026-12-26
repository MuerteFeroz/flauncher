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
import 'package:flauncher/widgets/settings/back_button_actions.dart';
import 'package:flauncher/widgets/settings/settings_card_tile.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

/// Agrupa todo lo relacionado con cómo responde el launcher al mando
/// (resaltado de foco, sonidos de navegación y botón Atrás), que antes
/// vivía suelto en la lista principal de Ajustes.
class RemoteControlPanelPage extends StatelessWidget {
  static const String routeName = "remote_control_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Consumer<SettingsService>(
      builder: (context, settingsService, __) => Column(
        children: [
          Text("Mando y navegación", style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SettingsSwitchTile(
                    autofocus: true,
                    icon: Symbols.filter_center_focus_rounded,
                    title: localizations.appCardHighlightAnimation,
                    subtitle: "Mostrar un borde blanco en la app enfocada (el resplandor de color se ve siempre)",
                    value: settingsService.appHighlightAnimationEnabled,
                    onChanged: (value) => settingsService.setAppHighlightAnimationEnabled(value),
                  ),
                  SettingsSwitchTile(
                    icon: Symbols.notifications_active_rounded,
                    title: localizations.appKeyClick,
                    subtitle: "Sonido al navegar entre apps",
                    value: settingsService.appKeyClickEnabled,
                    onChanged: (value) => settingsService.setAppKeyClickEnabled(value),
                  ),
                  SettingsNavTile(
                    icon: Symbols.arrow_back_rounded,
                    title: localizations.backButtonAction,
                    subtitle: "Qué hace el botón 'Atrás' del mando en el inicio",
                    onPressed: () async => await _backButtonActionDialog(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _backButtonActionDialog(BuildContext context) async {
    AppLocalizations localizations = AppLocalizations.of(context)!;
    SettingsService service = context.read<SettingsService>();

    final newAction = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
            title: Text(localizations.dialogTitleBackButtonAction),
            children: [
              SimpleDialogOption(
                child: Text(localizations.dialogOptionBackButtonActionDoNothing),
                onPressed: () => Navigator.pop(context, ""),
              ),
              SimpleDialogOption(
                child: Text(localizations.dialogOptionBackButtonActionShowClock),
                onPressed: () => Navigator.pop(context, BACK_BUTTON_ACTION_CLOCK),
              ),
              SimpleDialogOption(
                child: Text(localizations.dialogOptionBackButtonActionShowScreensaver),
                onPressed: () => Navigator.pop(context, BACK_BUTTON_ACTION_SCREENSAVER),
              )
            ]
        )
    );

    if (newAction != null) {
      await service.setBackButtonAction(newAction);
    }
  }
}
