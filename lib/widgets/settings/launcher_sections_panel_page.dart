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
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flauncher/widgets/settings/launcher_section_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import '../../models/category.dart';

class LauncherSectionsPanelPage extends StatelessWidget
{
  static const String routeName = "launcher_sections_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;
    return Column(
        children: [
          Text(localizations.launcherSections, style: Theme.of(context).textTheme.titleLarge),
          Divider(),
          Consumer<AppsService>(
            builder: (_, service, __) {
              List<LauncherSection> sections = service.launcherSections;

              return Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: sections.indexed.map((tuple) {
                      int index = tuple.$1;
                      bool last = index == sections.length - 1;

                      return _section(context, sections[index], index, last, index == 0);
                    }).toList(),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 4, width: 0),
          TextButton.icon(
            icon: Icon(Symbols.add_rounded),
            label: Text(localizations.addSection),
            onPressed: () {
              Navigator.pushNamed(context, LauncherSectionPanelPage.routeName);
            },
          ),
        ],
      );
  }

  Widget _section(BuildContext context, LauncherSection section, int index, bool last, bool autofocus) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    String title = localizations.spacer;
    if (section is Category) {
      title = section.name;
      
      if (title == localizations.spacer) {
        title = localizations.disambiguateCategoryTitle(title);
      }
    }
    
    return Padding(
      //key: Key(section.order.toString()),
      padding: const EdgeInsets.only(bottom: 10),
      child: EnsureVisible(
        alignment: 0.5,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF151922),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _SectionIconActionButton(
                icon: Symbols.arrow_upward_rounded,
                onPressed: index > 0 ? () => _move(context, index, index - 1) : null,
              ),
              const SizedBox(width: 8),
              _SectionIconActionButton(
                icon: Symbols.arrow_downward_rounded,
                onPressed: last ? null : () => _move(context, index, index + 1),
              ),
              const SizedBox(width: 8),
              _SectionIconActionButton(
                autofocus: autofocus,
                icon: Symbols.settings_rounded,
                onPressed: () {
                  Navigator.pushNamed(context, LauncherSectionPanelPage.routeName, arguments: index);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _move(BuildContext context, int oldIndex, int newIndex) async {
    await context.read<AppsService>().moveSection(oldIndex, newIndex);
  }
}

/// Botón de ícono con el mismo estilo "pro" que el resto de Ajustes,
/// con soporte para un estado deshabilitado (p. ej. mover arriba/abajo
/// en el primer/último elemento de la lista).
class _SectionIconActionButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool autofocus;

  const _SectionIconActionButton({required this.icon, required this.onPressed, this.autofocus = false});

  @override
  State<_SectionIconActionButton> createState() => _SectionIconActionButtonState();
}

class _SectionIconActionButtonState extends State<_SectionIconActionButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);
    final bool enabled = widget.onPressed != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        autofocus: widget.autofocus,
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
            color: accent.withOpacity(enabled ? (_hasFocus ? 0.3 : 0.14) : 0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _hasFocus && enabled ? accent : Colors.transparent, width: 2),
            // Mismo resplandor que el resto de los controles enfocables de
            // Ajustes (tarjetas de campo, chips, botones), para que este
            // botón no se sienta "menos" enfocado que ellos.
            boxShadow: _hasFocus && enabled
                ? [BoxShadow(color: accent.withOpacity(0.45), blurRadius: 14, spreadRadius: 1)]
                : null,
          ),
          child: Icon(widget.icon, color: enabled ? accent : Colors.white24, size: 20),
        ),
      ),
    );
  }
}
