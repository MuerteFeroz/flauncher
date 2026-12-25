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

import 'dart:typed_data';

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/add_to_category_dialog.dart';
import 'package:flauncher/widgets/application_info_panel.dart';
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import '../../models/app.dart';
import '../../models/category.dart';

class ApplicationsPanelPage extends StatefulWidget
{
  static const String routeName = "applications_panel";

  @override
  State<ApplicationsPanelPage> createState() => _ApplicationsPanelPageState();
}

class _ApplicationsPanelPageState extends State<ApplicationsPanelPage> {
  String _title = "";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    if (_title.isEmpty) {
      _title = localizations.tvApplications;
    }

    return DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Text(_title, style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            Material(
              type: MaterialType.transparency,
              child: TabBar(
                indicatorColor: accent,
                labelColor: accent,
                unselectedLabelColor: Colors.white.withOpacity(0.5),
                onTap: (index) {
                  switch (index) {
                    case 0:
                      setState(() => _title = localizations.tvApplications);
                      break;
                    case 1:
                      setState(() => _title = localizations.nonTvApplications);
                      break;
                    case 2:
                      setState(() => _title = localizations.hiddenApplications);
                      break;
                    default:
                      throw ArgumentError.value(index, "index");
                  }
                },
                tabs: const [
                  Focus(autofocus: true, child: Tab(icon: Icon(Symbols.tv_rounded))),
                  Tab(icon: Icon(Symbols.android_rounded)),
                  Tab(icon: Icon(Symbols.visibility_off_rounded)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: TabBarView(children: [_TVTab(), _SideloadedTab(), _HiddenTab()])),
          ],
        ),
      );
  }
}

class _TVTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Selector<AppsService, List<App>>(
        selector: (_, appsService) => appsService.applications.where((app) => !app.sideloaded && !app.hidden).toList(),
        builder: (context, applications, _) => ListView(
          children: applications
              .map((application) => EnsureVisible(alignment: 0.5, child: _AppListItem(application)))
              .toList(),
        ),
      );
}

class _SideloadedTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Selector<AppsService, List<App>>(
        selector: (_, appsService) => appsService.applications.where((app) => app.sideloaded && !app.hidden).toList(),
        builder: (context, applications, _) => ListView(
          children: applications
              .map((application) => EnsureVisible(alignment: 0.5, child: _AppListItem(application)))
              .toList(),
        ),
      );
}

class _HiddenTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Selector<AppsService, List<App>>(
        selector: (_, appsService) => appsService.applications.where((app) => app.hidden).toList(),
        builder: (context, applications, _) => ListView(
          children: applications
              .map((application) => EnsureVisible(alignment: 0.5, child: _AppListItem(application)))
              .toList(),
        ),
      );
}

class _AppListItem extends StatefulWidget
{
  final App application;

  const _AppListItem(this.application);

  @override
  State<StatefulWidget> createState() => _AppListItemState();
}

class _AppListItemState extends State<_AppListItem>
{
  late Future<ImageProvider> _iconLoadFuture;

  @override
  void initState() {
    super.initState();

    _iconLoadFuture = _loadAppIcon(Provider.of<AppsService>(context, listen: false));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF151922),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: FutureBuilder(
          future: _iconLoadFuture,
          builder: (context, snapshot) {
            Widget appIcon;

            if (snapshot.hasData) {
              appIcon = Image(image: snapshot.data!, height: 48, width: 48);
            }
            else if (snapshot.hasError) {
              appIcon = const Icon(Symbols.warning_rounded);
            }
            else {
              appIcon = const SizedBox(
                height: 48,
                width: 48,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              );
            }

            return Row(
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(8), child: appIcon),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.application.name,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!widget.application.hidden) ...[
                  _SettingsIconActionButton(
                    icon: Symbols.add_box_rounded,
                    onPressed: () => showDialog<Category>(
                      context: context,
                      builder: (_) => AddToCategoryDialog(widget.application),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                _SettingsIconActionButton(
                  icon: Symbols.info_rounded,
                  onPressed: () => showDialog(
                    context: context,
                    builder: (context) => ApplicationInfoPanel(
                      category: null,
                      application: widget.application,
                      applicationIcon: snapshot.data,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<ImageProvider> _loadAppIcon(AppsService service) async {
    Uint8List bytes = await service.getAppIcon(widget.application.packageName);
    return MemoryImage(bytes);
  }
}

/// Botón de ícono con el mismo estilo "pro" (resplandor en el color de
/// tema al enfocarlo) usado en las tarjetas de Ajustes.
class _SettingsIconActionButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _SettingsIconActionButton({required this.icon, required this.onPressed});

  @override
  State<_SettingsIconActionButton> createState() => _SettingsIconActionButtonState();
}

class _SettingsIconActionButtonState extends State<_SettingsIconActionButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: accent.withOpacity(0.15),
        onTap: widget.onPressed,
        onFocusChange: (focused) => setState(() => _hasFocus = focused),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withOpacity(_hasFocus ? 0.3 : 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _hasFocus ? accent : Colors.transparent, width: 2),
            boxShadow: _hasFocus
                ? [BoxShadow(color: accent.withOpacity(0.45), blurRadius: 14, spreadRadius: 1)]
                : null,
          ),
          child: Icon(widget.icon, color: accent, size: 20),
        ),
      ),
    );
  }
}
