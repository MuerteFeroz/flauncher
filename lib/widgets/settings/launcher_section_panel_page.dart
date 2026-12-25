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

import 'dart:async';

import 'package:flauncher/app_colors.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/category_header.dart';
import 'package:flauncher/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import '../../models/category.dart';

const List<Color> _categoryColorPalette = FLauncherColors.accentPalette;

class _SettingsState extends ChangeNotifier
{
  bool _changed;
  bool _creating;
  bool _deleted;
  bool _valid;
  LauncherSection? _section;
  LauncherSectionType _sectionType;

  void Function()? onSave;

  bool get changed => _changed;
  bool get creating => _creating;
  bool get deleted => _deleted;
  bool get valid => _valid;
  LauncherSection? get launcherSection => _section;
  LauncherSectionType get sectionType => _sectionType;

  _SettingsState(AppsService appsService, int? sectionIndex):
      _changed = false,
      _creating = false,
      _deleted = false,
      _valid = false,
      _sectionType = LauncherSectionType.Category
  {
    LauncherSection? launcherSection;
    List<LauncherSection> sections = appsService.launcherSections;
    if (sectionIndex != null && sectionIndex < sections.length) {
      launcherSection = sections[sectionIndex];
    }

    setLauncherSection(launcherSection, shouldNotifyListeners: false);
  }

  void setDeleted() {
    _deleted = true;
  }

  void setFlags(bool valid, bool changed)
  {
    if (_valid != valid || _changed != changed) {
      _valid = valid;
      _changed = changed;

      notifyListeners();
    }
  }

  void setLauncherSection(LauncherSection? section, {bool shouldNotifyListeners = true})
  {
    _section = section;

    _changed = false;
    _creating = false;
    _valid = false;
    _sectionType = LauncherSectionType.Category;

    if (section == null) {
      _creating = true;
    }
    else if (section is LauncherSpacer) {
      _sectionType = LauncherSectionType.Spacer;
    }

    _valid = false;
    _changed = creating;

    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  void setSectionType(LauncherSectionType sectionType)
  {
    assert(_creating);

    _changed = false;
    _valid = false;

    if (_sectionType != sectionType) {
      _sectionType = sectionType;

      if (sectionType == LauncherSectionType.Spacer) {
        _changed = true;
        _valid = true;
      }

      notifyListeners();
    }
  }
}

class LauncherSectionPanelPage extends StatelessWidget
{
  static const String routeName = "section_panel";

  final int? sectionIndex;

  LauncherSectionPanelPage({Key? key, this.sectionIndex}): super(key: key);

  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) {
        AppsService service = context.read();
        return _SettingsState(service, sectionIndex);
      },
      builder: (context, _) => Selector<_SettingsState, LauncherSectionType>(
        selector: (_, state) => state.sectionType,
        builder: (_, sectionType, __)  {
          _SettingsState state = context.read();
          LauncherSection? launcherSection = state.launcherSection;

          if (state.deleted) {
            return Container();
          }

          bool creating = state.creating;
          Widget sectionSpecificSettings;

          if (sectionType == LauncherSectionType.Category) {
            sectionSpecificSettings = _CategorySettings(
              category: launcherSection as Category?,
            );
          }
          else {
            sectionSpecificSettings = _LauncherSpacerSettings(
                spacer: launcherSection as LauncherSpacer?
            );
          }

          String title = localizations.newSection;
          if (!creating) {
            title = localizations.modifySection;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PanelHeader(
                title: title,
                onDelete: creating
                    ? null
                    : () async {
                        final String sectionName =
                            launcherSection is Category ? launcherSection.name : localizations.spacer;
                        final bool confirmed = await showConfirmDialog(
                          context,
                          title: localizations.deleteSectionConfirmTitle,
                          message: localizations.deleteSectionConfirmMessage(sectionName),
                        );
                        if (!confirmed) {
                          return;
                        }

                        state.setDeleted();
                        await context.read<AppsService>().deleteSection(sectionIndex!);
                        Navigator.of(context).pop();
                      },
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (creating)
                        _listTile(
                            context,
                            Text(localizations.type),
                            _proDropdown<LauncherSectionType>(
                              autofocus: true,
                              value: sectionType,
                              onChanged: (value) {
                                state.setSectionType(value!);
                              },
                              options: [
                                DropdownOption(LauncherSectionType.Category, localizations.category),
                                DropdownOption(LauncherSectionType.Spacer, localizations.spacer),
                              ]
                            )
                        ),

                      sectionSpecificSettings,
                    ]
                  )
                )
              ),
              Divider(color: Colors.white.withOpacity(0.08), height: 1),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: _ProActionButton(
                        label: localizations.cancel,
                        color: Colors.white,
                        filled: false,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Selector<_SettingsState, bool>(
                        selector: (context, state) => (state.valid && state.changed),
                        builder: (context, canSave, _) {
                          void Function()? onSavePressed = null;
                          if (canSave) {
                            onSavePressed = () {
                              if (state.onSave != null) {
                                state.onSave!();
                              }
                            };
                          }

                          return _ProActionButton(
                            label: localizations.save,
                            color: Colors.greenAccent[700]!,
                            onPressed: onSavePressed,
                          );
                        }
                      ),
                    ),
                  ],
                ),
              ),
            ]
          );
        }
      )
    );
  }
}

/// Encabezado del panel de secciones: antes era un título centrado seguido
/// de una línea divisoria gruesa, sin forma de volver salvo el botón
/// físico del mando. Ahora el título queda alineado a la izquierda, con un
/// botón de retroceso explícito al lado (siguiendo la sugerencia de
/// ChatGPT de "añadir un botón de regreso visible") y, si la sección ya
/// existe, un ícono de papelera al otro extremo en vez del botón rojo de
/// "Eliminar" a todo el ancho que había al final del formulario.
class _PanelHeader extends StatelessWidget {
  final String title;
  final Future<void> Function()? onDelete;

  const _PanelHeader({required this.title, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Symbols.arrow_back_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 10),
            _HeaderIconButton(
              icon: Symbols.delete_outline_rounded,
              destructive: true,
              onPressed: () => onDelete!(),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool destructive;

  const _HeaderIconButton({required this.icon, required this.onPressed, this.destructive = false});

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.destructive
        ? Colors.red[300]!
        : context.select<SettingsService, Color>((s) => s.highlightColor);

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
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withOpacity(_hasFocus ? 0.3 : 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _hasFocus ? accent : Colors.transparent, width: 2),
            // Mismo resplandor que el resto de los controles enfocables de
            // Ajustes (tarjetas de campo, chips, botones): antes este botón
            // solo cambiaba de borde al enfocarse, sin el resplandor que sí
            // tienen todos los demás, y se sentía "menos" enfocado que ellos.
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

/// Rótulo de grupo de campos ("INFORMACIÓN GENERAL", "ORGANIZACIÓN Y
/// DISTRIBUCIÓN"): siguiendo la sugerencia de ChatGPT de reorganizar el
/// formulario para que tenga menos ruido visual, los campos relacionados
/// se agrupan bajo un rótulo en vez de quedar todos sueltos uno debajo del
/// otro sin ninguna jerarquía entre ellos.
Widget _groupLabel(BuildContext context, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(6, 18, 6, 2),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white38,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
      ),
    );

class _CategorySettings extends StatefulWidget
{
  final Category? category;

  const _CategorySettings({
    this.category
  });

  @override
  State<StatefulWidget> createState() => _CategorySettingsState();
}

class _CategorySettingsState extends State<_CategorySettings>
{
  final FocusNode _textFieldFocusNode;
  
  late final TextEditingController _nameController;
  
  bool _ignoreTextFieldKeyEvent;
  CategorySort _categorySort;
  CategoryType _categoryType;
  int _columnsCount;
  int _rowHeight;
  String _name;
  Color? _color;

  late Category? _category;

  late bool _creating;

  _CategorySettingsState():
        _ignoreTextFieldKeyEvent = false,
        _categorySort = Category.Sort,
        _categoryType = Category.Type,
        _columnsCount = Category.ColumnsCount,
        _rowHeight = Category.RowHeight,
        _name = "",
        _textFieldFocusNode = FocusNode();

  @override
  void dispose() {
    super.dispose();

    _nameController.dispose();
    _textFieldFocusNode.dispose();
  }

  @override
  void initState() {
    super.initState();

    _category = widget.category;
    _creating = _category == null;

    if (!_creating) {
      _name = _category!.name;
      _categorySort = _category!.sort;
      _categoryType = _category!.type;
      _columnsCount = _category!.columnsCount;
      _rowHeight = _category!.rowHeight;
      _color = _category!.color;
    }

    _nameController = TextEditingController(text: _name);

    _SettingsState state = context.read();
    state.onSave = _save;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final FocusScopeNode focusScopeNode = FocusScope.of(context);
    focusScopeNode.onKeyEvent = (node, keyEvent) {
      if (_textFieldFocusNode.hasFocus && (keyEvent.logicalKey == LogicalKeyboardKey.arrowUp || keyEvent.logicalKey == LogicalKeyboardKey.arrowDown)) {
        if (!_ignoreTextFieldKeyEvent) {
          if (keyEvent.logicalKey == LogicalKeyboardKey.arrowUp) {
            _textFieldFocusNode.previousFocus();
          }
          if (keyEvent.logicalKey == LogicalKeyboardKey.arrowDown) {
            _textFieldFocusNode.nextFocus();
          }
        }

        _ignoreTextFieldKeyEvent = false;
      }
      else {
        _ignoreTextFieldKeyEvent = true;
      }

      return KeyEventResult.ignored;
    };
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;
    final Color themeAccent = context.select<SettingsService, Color>((s) => s.highlightColor);
    final Color previewAccent = _color ??
        FLauncherColors.themeDefaultAccents(themeAccent)[_name] ??
        CategoryHeader.defaultAccentByName[_name] ??
        const Color(0xFF00E5C7);

    return Column(
      children: [
        _groupLabel(context, "INFORMACIÓN GENERAL"),
        _listTile(
          context,
          Text(localizations.name),
          TextFormField(
            autovalidateMode: AutovalidateMode.always,
            controller: _nameController,
            focusNode: _textFieldFocusNode,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (value) {
              _name = value;
              _notifyChange();
            },
            validator: (value) {
              if (value!.isEmpty) {
                return localizations.mustNotBeEmpty;
              }

              return null;
            }
          )
        ),
        _listTile(
          context,
          Text("Color"),
          Padding(
            padding: EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _colorSwatch(null),
                for (final color in _categoryColorPalette) _colorSwatch(color),
              ],
            ),
          )
        ),

        _groupLabel(context, "ORGANIZACIÓN Y DISTRIBUCIÓN"),
        _listTile(
          context,
          Text(localizations.sort),
          _proChipSelector<CategorySort>(
            value: _categorySort,
            onChanged: (value) {
              setState(() {
                _categorySort = value!;
              });
              _notifyChange();
            },
            options: [
              DropdownOption(CategorySort.alphabetical, localizations.alphabetical),
              DropdownOption(CategorySort.manual, localizations.manual),
            ]
          )
        ),
        _listTile(
          context,
          Text(localizations.layout),
          _layoutSelector(
            value: _categoryType,
            onChanged: (value) {
              setState(() {
                _categoryType = value;
              });
              _notifyChange();
            },
          )
        ),
        if (_categoryType == CategoryType.grid)
          _listTile(
            context,
            Text(localizations.columnCount),
            _proChipSelector<int>(
              value: _columnsCount,
              options: [for (int i = 5; i <= 10; i++) i]
                  .map((value) => DropdownOption(value, value.toString()))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _columnsCount = value!;
                });
                _notifyChange();
              }
            )
          ),
        if (_categoryType == CategoryType.row)
          _listTile(
            context,
            Text(localizations.rowHeight),
            _proChipSelector<int>(
              value: _rowHeight,
              options: [for (int i = 80; i <= 150; i += 10) i]
                  .map((value) => DropdownOption(value, value.toString()))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _rowHeight = value!;
                });
                _notifyChange();
              }
            )
          ),

        _groupLabel(context, "VISTA PREVIA"),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _CategoryPreview(
            name: _name.isEmpty ? localizations.category : _name,
            accent: previewAccent,
            type: _categoryType,
            columnsCount: _columnsCount,
            rowHeight: _rowHeight,
          ),
        ),
      ]
    );
  }

  void _notifyChange()
  {

    String initialName = "";
    CategorySort initialSort = Category.Sort;
    CategoryType initialType = Category.Type;
    int initialColumnsCount = Category.ColumnsCount;
    int initialRowHeight = Category.RowHeight;
    if (_category != null) {
      initialName = _category!.name;
      initialSort = _category!.sort;
      initialType = _category!.type;
      initialColumnsCount = _category!.columnsCount;
      initialRowHeight = _category!.rowHeight;
    }
    Color? initialColor = _category?.color;

    bool dirty = initialSort != _categorySort || initialType != _categoryType
        || initialColumnsCount != _columnsCount
        || initialRowHeight != _rowHeight || initialName != _name
        || initialColor?.value != _color?.value;

    _SettingsState state = context.read();
    state.setFlags(_name.isNotEmpty, dirty);
  }

  Widget _colorSwatch(Color? color) {
    final bool selected = _color?.value == color?.value;
    final Color themeAccent = context.read<SettingsService>().highlightColor;
    final Color displayColor = color ??
        FLauncherColors.themeDefaultAccents(themeAccent)[_name] ??
        CategoryHeader.defaultAccentByName[_name] ??
        const Color(0xFF00E5C7);

    return _ColorSwatchButton(
      color: color,
      displayColor: displayColor,
      selected: selected,
      onTap: () {
        setState(() {
          _color = color;
        });
        _notifyChange();
      },
    );
  }

  Future<void> _save() async
  {
    final AppsService service = context.read();
    if (_creating) {
      await service.addCategory(_name, sort: _categorySort, type: _categoryType,
          columnsCount: _columnsCount, rowHeight: _rowHeight, color: _color
      );

      _SettingsState state = context.read();
      state.setLauncherSection(service.launcherSections[0]);
    }
    else {
      await service.updateCategory(_category!.id, _name, _categorySort,
          _categoryType, _columnsCount, _rowHeight, color: _color
      );

      _notifyChange();
    }
  }
}

class _LauncherSpacerSettings extends StatefulWidget
{
  final LauncherSpacer? spacer;

  const _LauncherSpacerSettings({this.spacer});

  @override
  State<StatefulWidget> createState() => _LauncherSpacerSettingsState();
}

class _LauncherSpacerSettingsState extends State<_LauncherSpacerSettings>
{
  final FocusNode _textFieldFocusNode;

  late final TextEditingController _valueController;

  bool _ignoreTextFieldKeyEvent;
  bool _valid;

  int? _numberValue;
  LauncherSpacer? _spacer;

  late bool _creating;

  _LauncherSpacerSettingsState():
        _valid = true,
        _ignoreTextFieldKeyEvent = false,
        _textFieldFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _spacer = widget.spacer;
    _creating = _spacer == null;

    int height = 10;
    if (_spacer != null) {
      height = _spacer!.height;
    }

    _numberValue = height;
    _valueController = TextEditingController(text: height.toString());
    context.read<_SettingsState>().onSave = _save;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final scope = FocusScope.of(context);
    scope.onKeyEvent = (node, keyEvent) {
      if (_textFieldFocusNode.hasFocus && (keyEvent.logicalKey == LogicalKeyboardKey.arrowUp || keyEvent.logicalKey == LogicalKeyboardKey.arrowDown)) {
        if (!_ignoreTextFieldKeyEvent) {
          if (keyEvent.logicalKey == LogicalKeyboardKey.arrowUp) {
            _textFieldFocusNode.previousFocus();
          }
          if (keyEvent.logicalKey == LogicalKeyboardKey.arrowDown) {
            _textFieldFocusNode.nextFocus();
          }
        }

        _ignoreTextFieldKeyEvent = false;
      }
      else {
        _ignoreTextFieldKeyEvent = true;
      }

      return KeyEventResult.ignored;
    };
  }

  @override
  void dispose() {
    super.dispose();

    _valueController.dispose();
    _textFieldFocusNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return _listTile(
      context,
      Text(localizations.height),
      Padding(
        padding: EdgeInsets.only(top: 4),
        child: TextFormField(
          autovalidateMode: AutovalidateMode.always,
          controller: _valueController,
          focusNode: _textFieldFocusNode,
          keyboardType: TextInputType.numberWithOptions(),
          textCapitalization: TextCapitalization.sentences,
          onChanged: (value) {
            _numberValue = int.tryParse(value);
            _valid = _numberValue != null && _numberValue! > 0 && _numberValue! < 500;

            _notifyChange();
          },
          validator: (value) {
            if (value!.isEmpty) {
              return localizations.mustNotBeEmpty;
            }

            if (!_valid) {
              return localizations.spacerMaxHeightRequirement;
            }

            return null;
          }
        )
      )
    );
  }

  void _notifyChange()
  {
    context.read<_SettingsState>().setFlags(_valid, _numberValue != _spacer?.height);
  }

  Future<void> _save() async
  {
    AppsService service = context.read();
    assert(_numberValue != null);
    if (_creating) {
      await service.addSpacer(_numberValue!);

      _SettingsState state = context.read();
      int index = service.launcherSections.length - 1;
      state.setLauncherSection(service.launcherSections[index]);
    }
    else {
      assert(_spacer != null);
      await service.updateSpacerHeight(_spacer!, _numberValue!);

      _notifyChange();
    }
  }
}

/// Dropdown con el mismo estilo "pro" (fondo propio, borde sutil, flecha
/// a juego) que el resto del formulario, en vez del `DropdownButton` plano
/// de Material que antes solo mostraba texto y una flechita diminuta.
/// Una opción de [_proDropdown]: valor interno + texto a mostrar.
class DropdownOption<T> {
  final T value;
  final String label;

  const DropdownOption(this.value, this.label);
}

Widget _proDropdown<T>({
  required T value,
  required List<DropdownOption<T>> options,
  required ValueChanged<T?> onChanged,
  bool autofocus = false,
}) =>
    _ProDropdown<T>(value: value, options: options, onChanged: onChanged, autofocus: autofocus);

class _ProDropdown<T> extends StatefulWidget {
  final T value;
  final List<DropdownOption<T>> options;
  final ValueChanged<T?> onChanged;
  final bool autofocus;

  const _ProDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
    required this.autofocus,
  });

  @override
  State<_ProDropdown<T>> createState() => _ProDropdownState<T>();
}

class _ProDropdownState<T> extends State<_ProDropdown<T>> {
  // El propio FocusNode se mantiene estable entre reconstrucciones: al
  // elegir un valor, la ruta modal del menú se cierra y Flutter puede
  // devolver el foco a cualquier otro sitio (por ejemplo, a las apps de
  // fondo) si no se lo pedimos explícitamente de vuelta a este control.
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF1C212B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: widget.value,
          isDense: true,
          isExpanded: true,
          autofocus: widget.autofocus,
          focusNode: _focusNode,
          icon: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Icon(Symbols.expand_more_rounded, size: 20, color: Colors.white.withOpacity(0.6)),
          ),
          dropdownColor: const Color(0xFF1C212B),
          borderRadius: BorderRadius.circular(10),
          // El botón cerrado solo muestra el texto plano del valor elegido:
          // el "chip" con borde de acento es para distinguir la opción
          // seleccionada dentro de la lista desplegada, no para el botón.
          selectedItemBuilder: (context) => widget.options
              .map((option) => Align(
                    alignment: Alignment.centerLeft,
                    child: Text(option.label, style: Theme.of(context).textTheme.bodySmall),
                  ))
              .toList(),
          items: widget.options
              .map((option) => DropdownMenuItem<T>(
                    value: option.value,
                    child: _DropdownChip(label: option.label, selected: option.value == widget.value, accent: accent),
                  ))
              .toList(),
          onChanged: (value) {
            widget.onChanged(value);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_focusNode.canRequestFocus) {
                _focusNode.requestFocus();
              }
            });
          },
        ),
      ),
    );
  }
}

/// Selector de chips seleccionables, en reemplazo de un `_proDropdown`
/// para campos de pocas opciones (Orden, Distribución, Row Height,
/// Columnas): sin menú desplegable, todas las opciones están siempre a
/// la vista y se eligen con un toque directo, igual que los swatches de
/// color de más arriba en este mismo formulario.
Widget _proChipSelector<T>({
  required T value,
  required List<DropdownOption<T>> options,
  required ValueChanged<T?> onChanged,
  bool autofocus = false,
}) =>
    Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (int i = 0; i < options.length; i++)
            _ChipOptionButton<T>(
              option: options[i],
              selected: options[i].value == value,
              autofocus: autofocus && i == 0,
              onTap: () => onChanged(options[i].value),
            ),
        ],
      ),
    );

class _ChipOptionButton<T> extends StatefulWidget {
  final DropdownOption<T> option;
  final bool selected;
  final bool autofocus;
  final VoidCallback onTap;

  const _ChipOptionButton({
    required this.option,
    required this.selected,
    required this.autofocus,
    required this.onTap,
  });

  @override
  State<_ChipOptionButton<T>> createState() => _ChipOptionButtonState<T>();
}

class _ChipOptionButtonState<T> extends State<_ChipOptionButton<T>> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      autofocus: widget.autofocus,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onFocusChange: (focused) => setState(() => _hasFocus = focused),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: widget.selected ? accent.withOpacity(0.22) : const Color(0xFF1C212B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: widget.selected ? accent : (_hasFocus ? Colors.white : Colors.white.withOpacity(0.12)),
            width: widget.selected ? 1.4 : (_hasFocus ? 2 : 1),
          ),
          boxShadow: _hasFocus
              ? [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 14, spreadRadius: 1)]
              : null,
        ),
        child: Text(
          widget.option.label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: widget.selected ? Colors.white : Colors.white.withOpacity(0.75),
            fontWeight: widget.selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Selector de "Distribución" (Row/Cuadrícula): en vez de un chip de texto
/// más, cada opción se dibuja como una tarjeta con un pequeño glifo que
/// representa visualmente filas u cuadrícula, siguiendo la sugerencia de
/// ChatGPT de reorganizar este campo para que se distinga de un vistazo,
/// sin tener que leer la etiqueta.
Widget _layoutSelector({
  required CategoryType value,
  required ValueChanged<CategoryType> onChanged,
}) =>
    Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: _LayoutOptionCard(
              type: CategoryType.row,
              label: "Fila",
              selected: value == CategoryType.row,
              onTap: () => onChanged(CategoryType.row),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _LayoutOptionCard(
              type: CategoryType.grid,
              label: "Cuadrícula",
              selected: value == CategoryType.grid,
              onTap: () => onChanged(CategoryType.grid),
            ),
          ),
        ],
      ),
    );

class _LayoutOptionCard extends StatefulWidget {
  final CategoryType type;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LayoutOptionCard({
    required this.type,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_LayoutOptionCard> createState() => _LayoutOptionCardState();
}

class _LayoutOptionCardState extends State<_LayoutOptionCard> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onFocusChange: (focused) => setState(() => _hasFocus = focused),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: widget.selected ? accent.withOpacity(0.18) : const Color(0xFF1C212B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.selected ? accent : (_hasFocus ? Colors.white : Colors.white.withOpacity(0.12)),
            width: widget.selected ? 1.4 : (_hasFocus ? 2 : 1),
          ),
          boxShadow: _hasFocus
              ? [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 14, spreadRadius: 1)]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LayoutGlyph(type: widget.type, color: widget.selected ? Colors.white : Colors.white54),
            const SizedBox(height: 10),
            Text(
              widget.label,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: widget.selected ? Colors.white : Colors.white.withOpacity(0.75),
                    fontWeight: widget.selected ? FontWeight.w600 : FontWeight.normal,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pequeño glifo: barras horizontales para "Fila", una grilla de puntos
/// para "Cuadrícula".
class _LayoutGlyph extends StatelessWidget {
  final CategoryType type;
  final Color color;

  const _LayoutGlyph({required this.type, required this.color});

  @override
  Widget build(BuildContext context) {
    if (type == CategoryType.row) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 4; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
              child: Container(
                width: 14,
                height: 9,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
              ),
            ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int row = 0; row < 2; row++)
          Padding(
            padding: EdgeInsets.only(top: row == 0 ? 0 : 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int col = 0; col < 4; col++)
                  Padding(
                    padding: EdgeInsets.only(left: col == 0 ? 0 : 4),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Vista previa en vivo de la sección mientras se edita: antes había que
/// guardar para ver si el color, la distribución o las columnas elegidas
/// quedaban bien. Siguiendo la sugerencia de ChatGPT, se arma una miniatura
/// con el mismo lenguaje visual (barra de acento + nombre) que las
/// categorías reales de la pantalla principal.
class _CategoryPreview extends StatelessWidget {
  static const List<IconData> _placeholderIcons = [
    Symbols.smart_display_rounded,
    Symbols.movie_rounded,
    Symbols.live_tv_rounded,
    Symbols.music_note_rounded,
    Symbols.sports_esports_rounded,
    Symbols.photo_camera_rounded,
  ];

  final String name;
  final Color accent;
  final CategoryType type;
  final int columnsCount;
  final int rowHeight;

  const _CategoryPreview({
    required this.name,
    required this.accent,
    required this.type,
    required this.columnsCount,
    required this.rowHeight,
  });

  @override
  Widget build(BuildContext context) {
    final int previewCount = type == CategoryType.row ? 6 : columnsCount * 2;
    // Para "Fila" la altura de la miniatura escala con el Row height
    // elegido (80-150), para que ese campo también se refleje en la vista
    // previa en vez de verse siempre igual lo que sea que se elija.
    final double tileHeight = type == CategoryType.row ? (rowHeight * 0.32).clamp(24, 48).toDouble() : 32;
    final double tileWidth =
        type == CategoryType.row ? tileHeight * 16 / 9 : (220 / columnsCount).clamp(26, 46).toDouble();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF11151D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 8),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < previewCount; i++)
                Container(
                  width: tileWidth,
                  height: tileHeight,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    _placeholderIcons[i % _placeholderIcons.length],
                    size: 14,
                    color: accent,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Una opción dentro de la lista desplegada de [_proDropdown], con el
/// mismo lenguaje visual (fondo oscuro, acento del tema) que el resto del
/// formulario, en vez de la fila plana por defecto de Material.
class _DropdownChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;

  const _DropdownChip({required this.label, required this.selected, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? accent.withOpacity(0.22) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? accent : Colors.transparent, width: 1.4),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          color: selected ? Colors.white : Colors.white.withOpacity(0.75),
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}

Widget _listTile(BuildContext context, Widget title, Widget subtitle, {Widget? trailing}) =>
    _FormCardTile(title: title, subtitle: subtitle, trailing: trailing);

/// Botón de acción con estilo "pro": el `ElevatedButton` de Material por
/// defecto apenas mostraba el foco del mando sobre un fondo de color. Este
/// widget dibuja un anillo y un resplandor bien visibles al enfocarse, y
/// atenúa fondo/texto cuando `onPressed` es nulo (acción deshabilitada).
class _ProActionButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool autofocus;
  // "Cancelar" ya no es un botón rojo más debajo de "Guardar": es una
  // acción secundaria con solo un borde sutil, al lado de "Guardar" en vez
  // de abajo, acorde a la sugerencia de ChatGPT de bajar el ruido visual
  // del formulario.
  final bool filled;

  const _ProActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
    this.autofocus = false,
    this.filled = true,
  });

  @override
  State<_ProActionButton> createState() => _ProActionButtonState();
}

class _ProActionButtonState extends State<_ProActionButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final Color background = widget.filled
        ? (enabled ? widget.color : Colors.white.withOpacity(0.08))
        : Colors.transparent;
    final Color textColor = widget.filled
        ? (enabled ? Colors.white : Colors.white.withOpacity(0.35))
        : (enabled ? Colors.white.withOpacity(0.85) : Colors.white.withOpacity(0.3));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        autofocus: widget.autofocus,
        canRequestFocus: enabled,
        onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hasFocus
                  ? Colors.white
                  : (widget.filled ? Colors.transparent : Colors.white.withOpacity(0.18)),
              width: 2,
            ),
            boxShadow: _hasFocus
                ? [BoxShadow(color: widget.color.withOpacity(0.55), blurRadius: 18, spreadRadius: 1)]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de un campo del formulario de Secciones, con el mismo estilo
/// "pro" que el resto de Ajustes: se resalta con el color de tema apenas
/// cualquiera de sus controles internos (campo de texto, dropdown, swatch
/// de color) recibe el foco. Sin esto no había ninguna señal visual de
/// dónde estaba el foco al navegar con el mando entre los campos.
class _FormCardTile extends StatefulWidget {
  final Widget title;
  final Widget subtitle;
  final Widget? trailing;

  const _FormCardTile({required this.title, required this.subtitle, this.trailing});

  @override
  State<_FormCardTile> createState() => _FormCardTileState();
}

class _FormCardTileState extends State<_FormCardTile> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Focus(
        canRequestFocus: false,
        onFocusChange: (focused) {
          setState(() => _hasFocus = focused);

          // El SingleChildScrollView del formulario no sigue el foco del
          // mando por sí solo (a diferencia de un campo de texto, que
          // Flutter sí desplaza automáticamente): sin esto, campos como
          // Row Height quedaban tapados por el divisor/los botones de
          // abajo al navegar hacia ellos con DPAD, visibles solo si el
          // usuario hacía scroll manualmente.
          if (focused) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                Scrollable.ensureVisible(context, alignment: 0.5, duration: const Duration(milliseconds: 180));
              }
            });
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          // En reposo, sin fondo ni borde: antes cada campo quedaba
          // envuelto en su propia tarjeta aun sin el foco encima, lo que
          // sumaba ruido visual con varios campos seguidos (ver sugerencia
          // de ChatGPT sobre el formulario "Modificar sección"). Solo al
          // enfocarse con el mando aparece el fondo y el borde de acento.
          decoration: BoxDecoration(
            color: _hasFocus ? const Color(0xFF151922) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hasFocus ? accent : Colors.transparent,
              width: _hasFocus ? 2 : 1,
            ),
            boxShadow: _hasFocus
                ? [BoxShadow(color: accent.withOpacity(0.45), blurRadius: 18, spreadRadius: 1)]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: ListTile(
              dense: true,
              minVerticalPadding: 8,
              title: widget.title,
              subtitle: widget.subtitle,
              trailing: widget.trailing,
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón de color del formulario de Secciones, con un marco de foco
/// visible (distinto del aro blanco de "seleccionado"), igual al patrón
/// ya usado en el diálogo de "Tema de color".
class _ColorSwatchButton extends StatefulWidget {
  final Color? color;
  final Color displayColor;
  final bool selected;
  final VoidCallback onTap;

  const _ColorSwatchButton({
    required this.color,
    required this.displayColor,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_ColorSwatchButton> createState() => _ColorSwatchButtonState();
}

class _ColorSwatchButtonState extends State<_ColorSwatchButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: widget.onTap,
      onFocusChange: (focused) => setState(() => _hasFocus = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.displayColor,
          border: Border.all(
            color: widget.selected ? Colors.white : (_hasFocus ? Colors.white : Colors.transparent),
            width: widget.selected ? 3 : 2,
          ),
          boxShadow: _hasFocus
              ? [BoxShadow(color: widget.displayColor.withOpacity(0.85), blurRadius: 14, spreadRadius: 2)]
              : null,
        ),
        child: widget.color == null
            ? Icon(Symbols.auto_awesome_rounded, size: 16, color: Colors.white.withOpacity(0.85))
            : (widget.selected ? const Icon(Symbols.check_rounded, size: 18, color: Colors.white) : null),
      ),
    );
  }
}
