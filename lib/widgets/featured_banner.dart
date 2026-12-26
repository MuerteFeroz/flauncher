import 'dart:async';

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/focused_app_notifier.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/category_header.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flauncher/widgets/fpro/fpro_focus_border.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:provider/provider.dart';

import '../models/app.dart';
import '../models/category.dart';
import '../models/tv_channel.dart';

const _selectKeys = [LogicalKeyboardKey.select, LogicalKeyboardKey.enter, LogicalKeyboardKey.gameButtonA];

/// Cuántos programas de "Continuar viendo" entran como máximo al carrusel
/// destacado (protagonismo, pero sin que opaquen del todo a las apps).
const _maxContinuingItems = 4;

enum _FeaturedKind { continuing, app }

/// Un ítem del carrusel: o bien contenido real en progreso (de "Continuar
/// viendo"), o bien una app destacada (su banner estático de Android TV).
class _FeaturedItem {
  final _FeaturedKind kind;
  final String key;
  final ImageProvider image;
  final TvProgram? program;
  final App? app;
  Color? dominantColor;

  _FeaturedItem.continuing(TvProgram program, this.image)
      : kind = _FeaturedKind.continuing,
        key = "program-${program.id}",
        program = program,
        app = null;

  _FeaturedItem.app(App app, this.image)
      : kind = _FeaturedKind.app,
        key = "app-${app.packageName}",
        program = null,
        app = app;
}

/// Carrusel destacado de la pantalla de inicio. Da protagonismo al contenido
/// real que el usuario venía viendo ("Continuar viendo", vía el sistema de
/// Canales de Android TV) y, para completar, rota también por las apps de la
/// sección "Favoritos" — mostrando su banner como una composición de marca
/// (color dominante + degradado) en vez de estirar el logo a pantalla
/// completa. Navegable con el mando: izquierda/derecha cambia de ítem,
/// seleccionar lo abre/continúa.
class FeaturedBanner extends StatefulWidget {
  final AppsService appsService;

  const FeaturedBanner({super.key, required this.appsService});

  @override
  State<FeaturedBanner> createState() => _FeaturedBannerState();
}

class _FeaturedBannerState extends State<FeaturedBanner> {
  static const Duration _rotationInterval = Duration(seconds: 7);
  static const Duration _crossfadeDuration = Duration(milliseconds: 500);

  final Map<String, Uint8List?> _bannerCache = {};
  final Map<String, Color?> _paletteCache = {};

  Timer? _timer;
  int _index = 0;
  List<_FeaturedItem> _continuingItems = [];
  List<_FeaturedItem> _appItems = [];
  List<_FeaturedItem> _items = [];
  String _loadedAppsKey = "";
  // Si dos recargas de apps quedan en vuelo a la vez (p. ej. el usuario edita
  // Favoritos dos veces seguido), la más vieja no debe poder pisar el
  // resultado de la más nueva al terminar después: cada _loadApps() guarda
  // con qué generación arrancó y solo aplica su resultado si sigue siendo la
  // generación vigente.
  int _appsLoadGeneration = 0;
  bool _hasFocus = false;
  // Si una ruta modal (Ajustes, un diálogo de confirmación...) está cubriendo
  // esta pantalla: no tiene sentido seguir rotando un banner que no se ve.
  bool _routeIsCurrent = true;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_focusHighlightModeChanged);
    _loadContinuing();
    _maybeReloadApps();
  }

  @override
  void didUpdateWidget(covariant FeaturedBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeReloadApps();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    if (isCurrent != _routeIsCurrent) {
      _routeIsCurrent = isCurrent;
      _restartTimer();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_focusHighlightModeChanged);
    _timer?.cancel();
    super.dispose();
  }

  void _focusHighlightModeChanged(FocusHighlightMode _) => setState(() {});

  Category? get _sourceCategory {
    for (final section in widget.appsService.launcherSections) {
      if (section is Category && section.name == "Favoritos") {
        return section;
      }
    }
    return null;
  }

  List<App> get _candidates => _sourceCategory?.applications ?? const [];

  Future<void> _loadContinuing() async {
    final programs = await widget.appsService.getWatchNextPrograms();
    final List<_FeaturedItem> items = [];

    for (final program in programs.take(_maxContinuingItems)) {
      final bytes = await widget.appsService.getProgramPoster(program.posterArtUri);
      if (bytes.isNotEmpty) {
        items.add(_FeaturedItem.continuing(program, MemoryImage(bytes)));
      }
    }

    if (!mounted) {
      return;
    }
    _continuingItems = items;
    _rebuildItems();
  }

  void _maybeReloadApps() {
    final candidates = _candidates;
    final key = candidates.map((app) => app.packageName).join(",");
    if (key != _loadedAppsKey) {
      _loadedAppsKey = key;
      _loadApps(candidates, ++_appsLoadGeneration);
    }
  }

  Future<void> _loadApps(List<App> candidates, int generation) async {
    final List<_FeaturedItem> items = [];

    for (final app in candidates) {
      Uint8List? bytes = _bannerCache[app.packageName];
      if (bytes == null) {
        bytes = await widget.appsService.getAppBanner(app.packageName);
        _bannerCache[app.packageName] = bytes;
      }
      if (bytes.isEmpty) {
        continue;
      }

      final image = MemoryImage(bytes);
      final item = _FeaturedItem.app(app, image);
      item.dominantColor = await _dominantColorFor(app.packageName, image);
      items.add(item);
    }

    if (!mounted || generation != _appsLoadGeneration) {
      return;
    }
    _appItems = items;
    _rebuildItems();
  }

  Future<Color?> _dominantColorFor(String packageName, ImageProvider image) async {
    if (_paletteCache.containsKey(packageName)) {
      return _paletteCache[packageName];
    }
    Color? color;
    try {
      final palette = await PaletteGenerator.fromImageProvider(image, maximumColorCount: 12);
      color = palette.dominantColor?.color ?? palette.vibrantColor?.color ?? palette.mutedColor?.color;
    } catch (_) {
      color = null;
    }
    _paletteCache[packageName] = color;
    return color;
  }

  void _rebuildItems() {
    if (!mounted) {
      return;
    }
    setState(() {
      _items = [..._continuingItems, ..._appItems];
      if (_index >= _items.length) {
        _index = 0;
      }
    });
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_items.length > 1 && !_hasFocus && _routeIsCurrent) {
      _timer = Timer.periodic(_rotationInterval, (_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _index = (_index + 1) % _items.length;
        });
      });
    }
  }

  void _goTo(int index) {
    if (_items.isEmpty) {
      return;
    }
    setState(() => _index = index % _items.length);
  }

  void _launchCurrent() {
    if (_items.isEmpty) {
      return;
    }
    final item = _items[_index];
    if (item.kind == _FeaturedKind.continuing) {
      widget.appsService.launchProgram(item.program!);
    } else {
      widget.appsService.launchApp(item.app!);
    }
  }

  KeyEventResult _onPressed(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (_items.length > 1) {
        _goTo((_index - 1 + _items.length) % _items.length);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (_items.length > 1) {
        _goTo((_index + 1) % _items.length);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (_selectKeys.contains(key)) {
      _launchCurrent();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onFocusChange(bool focused) {
    setState(() => _hasFocus = focused);
    _restartTimer();
    if (focused) {
      context.read<FocusedAppNotifier>().clear();
      Scrollable.ensureVisible(
        context,
        alignment: 0.0,
        curve: Curves.easeInOut,
        duration: const Duration(milliseconds: 150),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const SizedBox.shrink();
    }

    final item = _items[_index];
    final category = _sourceCategory;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FocusKeyboardListener(
        onPressed: (key) => _onPressed(key),
        builder: (context) {
          final bool highlighted = _hasFocus && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
          final Color highlightColor = context.select<SettingsService, Color>((s) => s.highlightColor);
          final Color categoryAccent = category != null
              ? CategoryHeader.accentFor(category, themeAccent: highlightColor)
              : highlightColor;

          final bool isContinuing = item.kind == _FeaturedKind.continuing;
          final Color labelAccent = isContinuing ? highlightColor : categoryAccent;
          final String eyebrow = isContinuing ? "CONTINUAR VIENDO" : "DESTACADO";
          final String? eyebrowSecondary = isContinuing ? item.program!.appLabel : category?.name;
          final String title = isContinuing ? item.program!.title : item.app!.name;
          final String actionLabel = isContinuing ? "Continuar" : "Abrir";

          return InkWell(
            focusColor: Colors.transparent,
            onTap: _launchCurrent,
            onFocusChange: _onFocusChange,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 170),
              curve: Curves.easeOut,
              decoration: FProFocusBorder.of(
                active: highlighted,
                color: highlightColor,
                radius: 16,
                blurRadius: 26,
                spreadRadius: 0,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: AspectRatio(
                  // Banner a todo el ancho (antes ocupaba solo la mitad):
                  // una relación más panorámica le da más presencia, al
                  // estilo del carrusel superior del menú nativo del TV box,
                  // sin que la franja de texto quede desproporcionadamente alta.
                  // 3.9 en vez de 3.4: algo menos alto, para que el resto de
                  // la pantalla (Continuar viendo, categorías) no quede tan
                  // empujado hacia abajo.
                  aspectRatio: 3.9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedSwitcher(
                        duration: _crossfadeDuration,
                        layoutBuilder: (currentChild, previousChildren) => Stack(
                          fit: StackFit.expand,
                          children: [
                            ...previousChildren,
                            if (currentChild != null) currentChild,
                          ],
                        ),
                        child: isContinuing
                            ? Image(
                                key: ValueKey(item.key),
                                image: item.image,
                                fit: BoxFit.cover,
                              )
                            : _AppBrandHero(
                                key: ValueKey(item.key),
                                image: item.image,
                                dominantColor: item.dominantColor,
                                fallbackColor: highlightColor,
                              ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Color.lerp(Colors.black, highlightColor, 0.18)!.withOpacity(0.75),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.5],
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color.lerp(Colors.black, highlightColor, 0.18)!.withOpacity(0.7),
                              ],
                              stops: const [0.5, 1.0],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 28,
                        bottom: 22,
                        // Limita el ancho del texto: con el banner a pantalla
                        // completa, dejarlo estirarse hasta el otro extremo
                        // lo alejaría demasiado de la imagen que describe.
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 4,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: labelAccent,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    eyebrow,
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  if (eyebrowSecondary != null && eyebrowSecondary.isNotEmpty) ...[
                                    Text(
                                      "  ·  ",
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white38),
                                    ),
                                    Text(
                                      eyebrowSecondary,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: Colors.white60,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  shadows: const [Shadow(color: Colors.black87, offset: Offset(1, 1), blurRadius: 10)],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Symbols.play_arrow_rounded, color: Color.lerp(Colors.black, highlightColor, 0.65), size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      actionLabel,
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: Color.lerp(Colors.black, highlightColor, 0.65),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_items.length > 1)
                        Positioned(
                          right: 20,
                          bottom: 20,
                          child: Row(
                            children: [
                              for (int i = 0; i < _items.length; i++)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  width: i == _index ? 22 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: i == _index ? Color.lerp(Colors.white, highlightColor, 0.4) : Colors.white38,
                                    borderRadius: BorderRadius.circular(3.5),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Fondo para un banner de app que solo trae su logo estático de Android TV
/// (recurso `android:banner`): en vez de estirarlo a pantalla completa
/// (`BoxFit.cover`, que lo pixela y recorta), lo muestra a tamaño contenido
/// sobre un campo de color generado a partir del color dominante de la
/// propia imagen — una "composición de marca" en vez de un logo gigante.
class _AppBrandHero extends StatelessWidget {
  final ImageProvider image;
  final Color? dominantColor;
  final Color fallbackColor;

  const _AppBrandHero({super.key, required this.image, required this.dominantColor, required this.fallbackColor});

  @override
  Widget build(BuildContext context) {
    final Color base = _baseColor;

    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.55, -0.1),
                radius: 1.3,
                colors: [Color.lerp(base, Colors.white, 0.14)!, base],
              ),
            ),
          ),
          Positioned(
            right: constraints.maxWidth * 0.08,
            top: constraints.maxHeight * 0.18,
            bottom: constraints.maxHeight * 0.18,
            width: constraints.maxWidth * 0.34,
            child: Image(image: image, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Color get _baseColor {
    final color = dominantColor ?? fallbackColor;
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness(hsl.lightness.clamp(0.14, 0.4))
        .withSaturation((hsl.saturation * 1.1).clamp(0.0, 1.0))
        .toColor();
  }
}
