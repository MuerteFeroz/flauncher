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

import 'package:flauncher/app_colors.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flauncher/widgets/settings/applications_panel_page.dart';
import 'package:flauncher/widgets/settings/launcher_sections_panel_page.dart';
import 'package:flauncher/widgets/settings/date_time_format_dialog.dart';
import 'package:flauncher/widgets/settings/flauncher_about_dialog.dart';
import 'package:flauncher/widgets/settings/status_bar_panel_page.dart';
import 'package:flauncher/widgets/settings/wallpaper_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:tuple/tuple.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import 'back_button_actions.dart';
import 'settings_card_tile.dart';

class SettingsPanelPage extends StatelessWidget {
  static const String routeName = "settings_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Consumer<SettingsService>(
      builder: (context, settingsService, __) => Column(
        children: [
          Text(localizations.settings, style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  EnsureVisible(
                    alignment: 0.5,
                    child: SettingsNavTile(
                      autofocus: true,
                      icon: Icons.apps,
                      title: localizations.applications,
                      subtitle: "Mostrar, ocultar y organizar las apps instaladas",
                      onPressed: () => Navigator.of(context).pushNamed(ApplicationsPanelPage.routeName),
                    ),
                  ),
                  SettingsNavTile(
                    icon: Icons.category,
                    title: localizations.launcherSections,
                    subtitle: "Crear y editar las secciones de la pantalla principal",
                    onPressed: () => Navigator.of(context).pushNamed(LauncherSectionsPanelPage.routeName),
                  ),
                  SettingsNavTile(
                    icon: Icons.wallpaper_outlined,
                    title: localizations.wallpaper,
                    subtitle: "Elegir el fondo de pantalla del launcher",
                    onPressed: () => Navigator.of(context).pushNamed(WallpaperPanelPage.routeName),
                  ),
                  SettingsNavTile(
                    icon: Icons.tips_and_updates,
                    title: localizations.statusBar,
                    subtitle: "Reloj, fecha y comportamiento de la barra superior",
                    onPressed: () => Navigator.of(context).pushNamed(StatusBarPanelPage.routeName),
                  ),
                  const Divider(),
                  SettingsNavTile(
                    icon: Icons.settings_outlined,
                    title: localizations.systemSettings,
                    subtitle: "Abrir los ajustes de Android TV",
                    onPressed: () => context.read<AppsService>().openSettings(),
                  ),
                  const Divider(),
                  SettingsNavTile(
                    icon: Icons.date_range,
                    title: localizations.dateAndTimeFormat,
                    subtitle: "Formato de la fecha y la hora mostradas",
                    onPressed: () async => await _dateTimeFormatDialog(context),
                  ),
                  SettingsNavTile(
                    icon: Icons.arrow_back,
                    title: localizations.backButtonAction,
                    subtitle: "Qué hace el botón 'Atrás' del mando en el inicio",
                    onPressed: () async => await _backButtonActionDialog(context),
                  ),
                  SettingsSwitchTile(
                    icon: Icons.filter_center_focus,
                    title: localizations.appCardHighlightAnimation,
                    subtitle: "Resaltar la app enfocada con el mando",
                    value: settingsService.appHighlightAnimationEnabled,
                    onChanged: (value) => settingsService.setAppHighlightAnimationEnabled(value),
                  ),
                  SettingsNavTile(
                    icon: Icons.palette_outlined,
                    title: "Tema de color",
                    subtitle: "Color de resaltado y de las secciones por defecto",
                    onPressed: () async => await _highlightColorDialog(context),
                  ),
                  SettingsSwitchTile(
                    icon: Icons.notifications_active,
                    title: localizations.appKeyClick,
                    subtitle: "Sonido al navegar entre apps",
                    value: settingsService.appKeyClickEnabled,
                    onChanged: (value) => settingsService.setAppKeyClickEnabled(value),
                  ),
                  SettingsSwitchTile(
                    icon: Icons.abc,
                    title: localizations.showCategoryTitles,
                    subtitle: "Mostrar el nombre de cada sección en la pantalla principal",
                    value: settingsService.showCategoryTitles,
                    onChanged: (value) => settingsService.setShowCategoryTitles(value),
                  ),
                  const Divider(),
                  SettingsNavTile(
                    icon: Icons.info_outline,
                    title: localizations.aboutFlauncher,
                    subtitle: "Versión y licencia de la aplicación",
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snapshot) => snapshot.connectionState == ConnectionState.done
                            ? FLauncherAboutDialog(packageInfo: snapshot.data!)
                            : Container(),
                      )
                    )
                  )
                ]
              )
            )
          )
        ]
      )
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

  Future<void> _highlightColorDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => const _HighlightColorDialog(),
    );
  }
}

/// Diálogo de "Tema de color": aplica cada cambio en vivo (paleta o
/// personalizado) para que se vea el resultado de inmediato en vez de
/// elegir "a ciegas", y permite elegir cualquier color vía Tono/Saturación/Brillo.
class _HighlightColorDialog extends StatefulWidget {
  const _HighlightColorDialog();

  @override
  State<_HighlightColorDialog> createState() => _HighlightColorDialogState();
}

class _HighlightColorDialogState extends State<_HighlightColorDialog> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(context.read<SettingsService>().highlightColor);
  }

  void _apply(Color color) {
    setState(() => _hsv = HSVColor.fromColor(color));
    context.read<SettingsService>().setHighlightColorValue(color.value);
  }

  void _applyAutomatic() {
    setState(() => _hsv = HSVColor.fromColor(FLauncherColors.amber));
    context.read<SettingsService>().setHighlightColorValue(null);
  }

  void _applyHsv(HSVColor hsv) {
    setState(() => _hsv = hsv);
    context.read<SettingsService>().setHighlightColorValue(hsv.toColor().value);
  }

  @override
  Widget build(BuildContext context) {
    final int? current = context.select<SettingsService, int?>((s) => s.highlightColorValue);
    final Color previewColor = _hsv.toColor();

    return SimpleDialog(
      title: const Text("Tema de color"),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Define el color de resaltado y los colores por defecto de "
            "las secciones, para que se vean coordinados. Los cambios se "
            "aplican al instante.",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: previewColor,
                  border: Border.all(color: Colors.white24, width: 2),
                  boxShadow: [BoxShadow(color: previewColor.withOpacity(0.6), blurRadius: 14, spreadRadius: 1)],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "Vista previa en vivo",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _highlightColorSwatch(context, null, current),
              for (final color in FLauncherColors.accentPalette) _highlightColorSwatch(context, color, current),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Personalizado",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        _hsvSlider(
          label: "Tono",
          value: _hsv.hue,
          min: 0,
          max: 360,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withHue(value)),
        ),
        _hsvSlider(
          label: "Saturación",
          value: _hsv.saturation,
          min: 0,
          max: 1,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withSaturation(value)),
        ),
        _hsvSlider(
          label: "Brillo",
          value: _hsv.value,
          min: 0,
          max: 1,
          color: previewColor,
          onChanged: (value) => _applyHsv(_hsv.withValue(value)),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cerrar"),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hsvSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ),
          Expanded(
            child: Slider(
              value: value,
              min: min,
              max: max,
              activeColor: color,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _highlightColorSwatch(BuildContext context, Color? color, int? current) {
    final bool selected = color?.value == current || (color == null && current == null);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => color == null ? _applyAutomatic() : _apply(color),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color ?? FLauncherColors.amber,
          border: selected ? Border.all(color: Colors.white, width: 3) : null,
        ),
        child: color == null
            ? const Icon(Icons.auto_awesome, size: 16, color: Colors.black)
            : selected
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
      ),
    );
  }
}
