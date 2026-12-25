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


import 'package:flauncher/custom_traversal_policy.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/apps_grid.dart';
import 'package:flauncher/widgets/category_row.dart';
import 'package:flauncher/widgets/featured_banner.dart';
import 'package:flauncher/widgets/launcher_alternative_view.dart';
import 'package:flauncher/widgets/focus_aware_app_bar.dart';
import 'package:flauncher/widgets/tv_channels_section.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import 'models/category.dart';

class FLauncher extends StatelessWidget {
  const FLauncher();

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: RowByRowTraversalPolicy(),
    child: Stack(
      children: [
        Consumer<WallpaperService>(
          builder: (_, wallpaperService, __) => _wallpaper(context, wallpaperService)
        ),
        IgnorePointer(
          child: Selector<SettingsService, int>(
            selector: (_, settings) => settings.backgroundDarkening,
            builder: (_, darkening, __) => darkening == 0
                ? const SizedBox.shrink()
                : Container(color: Colors.black.withOpacity(darkening / 100)),
          ),
        ),
        Consumer<LauncherState>(
          builder: (_, state, child) => Visibility(
            child: child!,
            replacement: const Center(
              child: AlternativeLauncherView()
            ),
            visible: state.launcherVisible
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: FocusAwareAppBar(),
            body: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Consumer<AppsService>(
                builder: (context, appsService, _) {
                  if (appsService.initialized) {
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FeaturedBanner(appsService: appsService),
                          TvChannelsSection(appsService: appsService),
                          _sections(context, appsService.launcherSections),
                        ],
                      ),
                    );
                  }
                  else {
                    return _emptyState(context);
                  }
                }
              )
            )
          )
        )
      ]
    )
  );

  Widget _sections(BuildContext context, List<LauncherSection> sections) {
    // Paquete de la app que debería recuperar el foco: la última enfocada
    // antes de salir del launcher, si todavía existe entre las apps
    // visibles. Si no, ninguna sección fuerza el foco salvo la primera
    // (comportamiento de siempre).
    final String? lastFocused = context.read<SettingsService>().lastFocusedAppPackageName;
    final bool lastFocusedStillExists = lastFocused != null &&
        sections.any((s) => s is Category && s.applications.any((a) => a.packageName == lastFocused));
    final String? autofocusPackageName = lastFocusedStillExists ? lastFocused : null;

    bool firstCategorySeen = false;

    return Column(
      children: sections.map((section) {
        final Key sectionKey = Key(section.id.toString());
        final Widget categoryWidget;

        if (section is LauncherSpacer) {
          return SizedBox(key: sectionKey, height: section.height.toDouble());
        }

        Category category = section as Category;
        final bool isFirstSection = !firstCategorySeen;
        firstCategorySeen = true;

        switch (category.type) {
          case CategoryType.row:
            categoryWidget = CategoryRow(
                key: sectionKey,
                category: category,
                applications: category.applications,
                autofocusPackageName: autofocusPackageName,
                isFirstSection: isFirstSection
            );
          case CategoryType.grid:
            categoryWidget = AppsGrid(
                key: sectionKey,
                category: category,
                applications: category.applications,
                autofocusPackageName: autofocusPackageName,
                isFirstSection: isFirstSection
            );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: categoryWidget
        );
      }).toList(),
    );
  }

  Widget _wallpaper(BuildContext context, WallpaperService wallpaperService) {
    if (wallpaperService.wallpaper != null) {
      final physicalSize = MediaQuery.sizeOf(context);
      return Image(
        image: wallpaperService.wallpaper!,
        key: const Key("background"),
        fit: BoxFit.cover,
        height: physicalSize.height,
        width: physicalSize.width
      );
    }
    else {
      return Container(key: const Key("background"), decoration: BoxDecoration(gradient: wallpaperService.gradient.gradient));
    }
  }

  Widget _emptyState(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(localizations.loading, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
