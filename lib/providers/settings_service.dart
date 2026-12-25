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

import 'dart:async';
import 'dart:ui';

import 'package:flauncher/app_colors.dart';
import 'package:flauncher/models/category.dart';
import 'package:flauncher/widgets/settings/back_button_actions.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:shared_preferences/shared_preferences.dart';

const _appHighlightAnimationEnabledKey = "app_highlight_animation_enabled";
const _highlightColorValueKey = "highlight_color_value";
const _appKeyClickEnabledKey = "app_key_click_enabled";
const _autoHideAppBar = "auto_hide_app_bar";
const _gradientUuidKey = "gradient_uuid";
const _backButtonAction = "back_button_action";
const _dateFormat = "date_format";
const _showCategoryTitles = "show_category_titles";
const _showDateInStatusBar = "show_date_in_status_bar";
const _showTimeInStatusBar = "show_time_in_status_bar";
const _timeFormat = "time_format";
const _cardSizeRowHeightKey = "card_size_row_height";
const _appsPerRowKey = "apps_per_row";
const _backgroundDarkeningKey = "background_darkening";
const _lastFocusedAppPackageNameKey = "last_focused_app_package_name";

class SettingsService extends ChangeNotifier {
  static final defaultDateFormat = "EEEE d";
  static final defaultTimeFormat = "H:mm";
  final SharedPreferences _sharedPreferences;


  bool get appHighlightAnimationEnabled => _sharedPreferences.getBool(_appHighlightAnimationEnabledKey) ?? true;

  int? get highlightColorValue => _sharedPreferences.getInt(_highlightColorValueKey);

  Color get highlightColor =>
      highlightColorValue == null ? FLauncherColors.amber : Color(highlightColorValue!);

  bool get appKeyClickEnabled => _sharedPreferences.getBool(_appKeyClickEnabledKey) ?? true;

  bool get autoHideAppBarEnabled => _sharedPreferences.getBool(_autoHideAppBar) ?? false;

  bool get showCategoryTitles => _sharedPreferences.getBool(_showCategoryTitles) ?? true;

  bool get showDateInStatusBar => _sharedPreferences.getBool(_showDateInStatusBar) ?? true;

  bool get showTimeInStatusBar => _sharedPreferences.getBool(_showTimeInStatusBar) ?? true;

  String? get gradientUuid => _sharedPreferences.getString(_gradientUuidKey);

  String get backButtonAction => _sharedPreferences.getString(_backButtonAction) ?? BACK_BUTTON_ACTION_NOTHING;

  String get dateFormat => _sharedPreferences.getString(_dateFormat) ?? defaultDateFormat;

  String get timeFormat => _sharedPreferences.getString(_timeFormat) ?? defaultTimeFormat;

  /// Última altura de tarjeta (px) aplicada en bloque a las secciones de
  /// tipo fila mediante el ajuste "Tamaño de tarjeta". Solo se usa para
  /// resaltar el botón seleccionado; cada sección guarda su propio valor.
  int get cardSizeRowHeight => _sharedPreferences.getInt(_cardSizeRowHeightKey) ?? Category.RowHeight;

  /// Última cantidad de columnas aplicada en bloque a las secciones de tipo
  /// grilla mediante el ajuste "Aplicaciones por fila".
  int get appsPerRow => _sharedPreferences.getInt(_appsPerRowKey) ?? Category.ColumnsCount;

  /// Oscurecimiento adicional sobre el fondo/fondo de pantalla, de 0 a 100.
  int get backgroundDarkening => _sharedPreferences.getInt(_backgroundDarkeningKey) ?? 0;

  /// Paquete de la última app que tuvo el foco en la pantalla principal, para
  /// devolver el foco ahí si el proceso se recrea (por ejemplo, el sistema
  /// descarta el launcher en segundo plano mientras se usa otra app).
  String? get lastFocusedAppPackageName => _sharedPreferences.getString(_lastFocusedAppPackageNameKey);

  SettingsService(
    this._sharedPreferences
  );

  Future<void> set(String key, bool value) async {
    await _sharedPreferences.setBool(key, value);
    notifyListeners();
  }

  Future<void> setAppHighlightAnimationEnabled(bool value) async {
    return set(_appHighlightAnimationEnabledKey, value);
  }

  Future<void> setHighlightColorValue(int? value) async {
    if (value == null) {
      await _sharedPreferences.remove(_highlightColorValueKey);
    } else {
      await _sharedPreferences.setInt(_highlightColorValueKey, value);
    }
    notifyListeners();
  }

  Future<void> setAppKeyClickEnabled(bool value) async {
    return set(_appKeyClickEnabledKey, value);
  }

  /// Se guarda en cada cambio de foco en la pantalla principal: no notifica
  /// a los listeners para no disparar un rebuild de toda la UI que escucha
  /// SettingsService por cada tarjeta que el usuario recorre con el mando.
  Future<void> setLastFocusedAppPackageNameSilently(String packageName) =>
      _sharedPreferences.setString(_lastFocusedAppPackageNameKey, packageName);

  Future<void> setAutoHideAppBarEnabled(bool value) async {
    return set(_autoHideAppBar, value);
  }

  Future<void> setGradientUuid(String value) async {
    await _sharedPreferences.setString(_gradientUuidKey, value);
    notifyListeners();
  }

  Future<void> setBackButtonAction(String value) async {
    await _sharedPreferences.setString(_backButtonAction, value);
    notifyListeners();
  }

  Future<void> setDateTimeFormat(String dateFormatString, String timeFormatString) async {
    await Future.wait([
      _sharedPreferences.setString(_dateFormat, dateFormatString),
      _sharedPreferences.setString(_timeFormat, timeFormatString)
    ]);
    notifyListeners();
  }

  Future<void> setShowCategoryTitles(bool show) async {
    return set(_showCategoryTitles, show);
  }

  Future<void> setShowDateInStatusBar(bool show) async {
    return set(_showDateInStatusBar, show);
  }

  Future<void> setShowTimeInStatusBar(bool show) async {
    return set(_showTimeInStatusBar, show);
  }

  Future<void> setCardSizeRowHeight(int rowHeight) async {
    await _sharedPreferences.setInt(_cardSizeRowHeightKey, rowHeight);
    notifyListeners();
  }

  Future<void> setAppsPerRow(int columnsCount) async {
    await _sharedPreferences.setInt(_appsPerRowKey, columnsCount);
    notifyListeners();
  }

  Future<void> setBackgroundDarkening(int percent) async {
    await _sharedPreferences.setInt(_backgroundDarkeningKey, percent);
    notifyListeners();
  }
}
