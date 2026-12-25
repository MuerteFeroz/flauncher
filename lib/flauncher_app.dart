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

import 'package:flauncher/actions.dart';
import 'package:flauncher/app_colors.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

import 'flauncher.dart';

class FLauncherApp extends StatelessWidget
{
  static const PrioritizedIntents _backIntents = PrioritizedIntents(orderedIntents: [
    DismissIntent(),
    BackIntent()
  ]);

  static const MaterialColor _swatch = MaterialColor(0xFFF5A623, <int, Color>{
    50: Color(0xFFFFE9C2),
    100: Color(0xFFFBCB73),
    200: FLauncherColors.cyan,
    300: FLauncherColors.card,
    400: FLauncherColors.background,
    500: FLauncherColors.amber,
    600: Color(0xFFD98C16),
    700: Color(0xFFB26F0E),
    800: FLauncherColors.surface,
    900: Color(0xFF05070B),
  });

  const FLauncherApp();

  @override
  Widget build(BuildContext context) {
    AppsService appsService = context.read<AppsService>();
    LauncherState launcherState = context.read<LauncherState>();
    launcherState.refresh(appsService);

    // El acento global es elegido por el usuario en Ajustes > Apariencia >
    // Tema de color: se escucha (watch, no read) para que los controles
    // nativos de Flutter que toman su color del Theme en vez de leerlo
    // directo de SettingsService (cursor y selección de texto, borde de
    // foco de los campos) también queden coordinados con el resto.
    final Color accent = context.watch<SettingsService>().highlightColor;

    return MaterialApp(
      shortcuts: {
        ...WidgetsApp.defaultShortcuts,
        const SingleActivator(LogicalKeyboardKey.escape): _backIntents,
        const SingleActivator(LogicalKeyboardKey.gameButtonB): _backIntents,
        const SingleActivator(LogicalKeyboardKey.select): const ActivateIntent()
      },
      actions: {
        ...WidgetsApp.defaultActions,
        BackIntent: BackAction(context),
        DirectionalFocusIntent: SoundFeedbackDirectionalFocusAction(context)
      },
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      title: 'FLauncher',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primarySwatch: _swatch,
        colorScheme: ColorScheme.dark(
          primary: accent,
          secondary: FLauncherColors.cyan,
          surface: FLauncherColors.card,
        ),
        cardColor: FLauncherColors.card,
        canvasColor: FLauncherColors.card,
        dialogBackgroundColor: FLauncherColors.background,
        scaffoldBackgroundColor: FLauncherColors.background,
        textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: Colors.white)),
        appBarTheme: const AppBarTheme(elevation: 0, backgroundColor: Colors.transparent),
        typography: Typography.material2018(),
        inputDecorationTheme: InputDecorationTheme(
          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: accent)),
          labelStyle: Typography.material2018().white.bodyMedium,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: accent,
          selectionColor: accent,
          selectionHandleColor: accent,
        ),
      ),
      home: Builder(
        builder: (context) => PopScope(
          canPop: false,
          child: FLauncher(),
          onPopInvoked: (didPop) {
            LauncherState launcherState = context.read<LauncherState>();
            launcherState.handleBackNavigation(context);
          }
        )
      ),
    );
  }
}
