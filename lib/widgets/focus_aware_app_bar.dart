import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../providers/settings_service.dart';
import 'date_time_widget.dart';
import 'focused_app_info_bar.dart';
import 'network_widget.dart';

class FocusAwareAppBar extends StatefulWidget implements PreferredSizeWidget
{
  @override
  State<StatefulWidget> createState() {
    return _FocusAwareAppBarState();
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _FocusAwareAppBarState extends State<FocusAwareAppBar>
{
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    return Selector<SettingsService, bool>(
      selector: (_, settings) => settings.autoHideAppBarEnabled,
      builder: (context, autoHide, widget) {
        if (autoHide) {
          return Focus(
            canRequestFocus: false,
            child: AnimatedContainer(
              curve: Curves.decelerate,
              duration: Duration(milliseconds: 250),
              height: focused ? kToolbarHeight : 0,
              child: widget!
            ),
            onFocusChange: (hasFocus) {
              this.setState(() {
                focused = hasFocus;
              });
            }
          );
        }

        return widget!;
      },
      child: AppBar(
        titleSpacing: 0,
        title: const FocusedAppInfoBar(),
        actions: [
          const _SettingsButton(),
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: NetworkWidget(),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 32),
            child: Selector<SettingsService,
                ({
                  bool showDateInStatusBar,
                  bool showTimeInStatusBar,
                  String dateFormat,
                  String timeFormat })>(
              selector: (context, service) => (
              showDateInStatusBar: service.showDateInStatusBar,
              showTimeInStatusBar: service.showTimeInStatusBar,
              dateFormat: service.dateFormat,
              timeFormat: service.timeFormat),
              builder: (context, dateTimeSettings, _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // La hora es el dato que más importa de un vistazo (y el
                    // único visible en pantallas de reposo): más grande y en
                    // negrita. La fecha, al lado, en un tamaño y peso menor,
                    // como un dato secundario.
                    if (dateTimeSettings.showDateInStatusBar)
                      Flexible(
                          // Key fija: sin ella, al ocultar la fecha, Flutter
                          // reconciliaba por posición y confundía este hijo
                          // con el de la hora (índice 1 -> 0), remontando su
                          // estado y reiniciando el Timer interno de
                          // DateTimeWidget — la hora "desaparecía" un frame y
                          // podía quedar duplicada al volver a mostrar la
                          // fecha (FPRO-13).
                          key: const ValueKey("date"),
                          child: DateTimeWidget(dateTimeSettings.dateFormat,
                            updateInterval: const Duration(minutes: 1),
                            textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                              fontWeight: FontWeight.normal,
                              color: Colors.white70,
                              shadows: [
                                const Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 8)
                              ],
                            ),
                          )
                      ),
                    if (dateTimeSettings.showDateInStatusBar && dateTimeSettings.showTimeInStatusBar)
                      const SizedBox(width: 16),
                    if (dateTimeSettings.showTimeInStatusBar)
                      Flexible(
                        key: const ValueKey("time"),
                        child: DateTimeWidget(dateTimeSettings.timeFormat,
                          textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.bold,
                            shadows: [
                              const Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 8)
                            ],
                          )
                        )
                      )
                  ]
                );
              },
            ),
          ),
        ],
      )
    );
  }
}

/// Botón de Ajustes de la barra superior: mismo tamaño/grosor que
/// [NetworkWidget] (ver FPRO-12), con un halo de foco igual al del resto del
/// sistema FPro*, pero sin el fondo sólido de las tarjetas de Ajustes — ese
/// estilo no pega sobre una barra transparente que flota sobre el fondo.
class _SettingsButton extends StatefulWidget {
  const _SettingsButton();

  @override
  State<_SettingsButton> createState() => _SettingsButtonState();
}

class _SettingsButtonState extends State<_SettingsButton> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() => setState(() => _hasFocus = _focusNode.hasFocus);

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: FProFocusGlow.of(active: _hasFocus, color: accent, blurRadius: 14, opacity: 0.4),
      ),
      child: IconButton(
        focusNode: _focusNode,
        iconSize: 24,
        splashRadius: 24,
        icon: const Icon(Symbols.settings_rounded,
          size: 24,
          shadows: [
            Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2))
          ],
        ),
        onPressed: () => showDialog(context: context, builder: (_) => const SettingsPanel()),
        focusColor: Colors.transparent,
      ),
    );
  }
}
