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

import 'package:flauncher/gradients.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

class GradientPanelPage extends StatelessWidget {
  static const String routeName = "gradient_panel";

  @override
  Widget build(BuildContext context) {
    final String? currentUuid = context.select<WallpaperService, String?>(
      (s) => s.wallpaper == null ? s.gradient.uuid : null,
    );

    return Column(
      children: [
        Text(AppLocalizations.of(context)!.gradientPanelTitle, style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 4 / 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: FLauncherGradients.all
                .map((gradient) => EnsureVisible(
                      alignment: 0.5,
                      child: _GradientCard(
                        gradient: gradient,
                        selected: gradient.uuid == currentUuid,
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _GradientCard extends StatefulWidget {
  final FLauncherGradient gradient;
  final bool selected;

  const _GradientCard({required this.gradient, required this.selected});

  @override
  State<_GradientCard> createState() => _GradientCardState();
}

class _GradientCardState extends State<_GradientCard> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: widget.selected ? accent : (_hasFocus ? Colors.white : Colors.transparent),
                width: widget.selected ? 3 : 2,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              children: [
                InkWell(
                  autofocus: widget.gradient == FLauncherGradients.greatWhale,
                  focusColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onFocusChange: (focused) => setState(() => _hasFocus = focused),
                  onTap: () => context.read<WallpaperService>().setGradient(widget.gradient),
                  child: Container(decoration: BoxDecoration(gradient: widget.gradient.gradient)),
                ),
                if (widget.selected)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                        boxShadow: [BoxShadow(color: accent.withOpacity(0.6), blurRadius: 8, spreadRadius: 1)],
                      ),
                      child: const Icon(Symbols.check_rounded, size: 14, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AnimatedDefaultTextStyle(
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontWeight: widget.selected ? FontWeight.w700 : FontWeight.normal,
                  color: widget.selected ? accent : (_hasFocus ? Colors.white : null),
                ),
            duration: const Duration(milliseconds: 150),
            child: Text(widget.gradient.name, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}
