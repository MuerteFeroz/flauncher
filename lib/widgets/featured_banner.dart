import 'dart:async';
import 'dart:typed_data';

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/focused_app_notifier.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/app.dart';
import '../models/category.dart';

const _selectKeys = [LogicalKeyboardKey.select, LogicalKeyboardKey.enter, LogicalKeyboardKey.gameButtonA];

/// Banner destacado, rotando entre los banners reales (Android TV) de las
/// apps de la categoría "Favoritos", al estilo del carrusel superior del
/// menú nativo del TV box. Navegable con el mando: izquierda/derecha cambia
/// de app destacada, seleccionar la abre.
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

  Timer? _timer;
  int _index = 0;
  List<_FeaturedItem> _items = [];
  String _loadedKey = "";
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_focusHighlightModeChanged);
    _maybeReload();
  }

  @override
  void didUpdateWidget(covariant FeaturedBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeReload();
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_focusHighlightModeChanged);
    _timer?.cancel();
    super.dispose();
  }

  void _focusHighlightModeChanged(FocusHighlightMode _) => setState(() {});

  List<App> get _candidates {
    for (final section in widget.appsService.launcherSections) {
      if (section is Category && section.name == "Favoritos") {
        return section.applications;
      }
    }
    return const [];
  }

  void _maybeReload() {
    final candidates = _candidates;
    final key = candidates.map((app) => app.packageName).join(",");
    if (key != _loadedKey) {
      _loadedKey = key;
      _loadBanners(candidates);
    }
  }

  Future<void> _loadBanners(List<App> candidates) async {
    final List<_FeaturedItem> items = [];

    for (final app in candidates) {
      Uint8List? bytes = _bannerCache[app.packageName];
      if (bytes == null) {
        bytes = await widget.appsService.getAppBanner(app.packageName);
        _bannerCache[app.packageName] = bytes;
      }
      if (bytes.isNotEmpty) {
        items.add(_FeaturedItem(app, MemoryImage(bytes)));
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _items = items;
      if (_index >= _items.length) {
        _index = 0;
      }
    });

    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_items.length > 1 && !_hasFocus) {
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
    widget.appsService.launchApp(_items[_index].app);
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: Alignment.topLeft,
        child: FractionallySizedBox(
          widthFactor: 0.5,
          alignment: Alignment.topLeft,
          child: FocusKeyboardListener(
        onPressed: (key) => _onPressed(key),
        builder: (context) {
          final bool highlighted = _hasFocus && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
          final Color highlightColor = context.select<SettingsService, Color>((s) => s.highlightColor);

          return InkWell(
            focusColor: Colors.transparent,
            onTap: _launchCurrent,
            onFocusChange: _onFocusChange,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 170),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: highlighted ? Border.all(color: highlightColor, width: 3) : null,
                boxShadow: highlighted
                    ? [BoxShadow(color: highlightColor.withOpacity(0.45), blurRadius: 26, spreadRadius: 0)]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: AspectRatio(
                  aspectRatio: 2,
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
                        child: Image(
                          key: ValueKey(item.app.packageName),
                          image: item.image,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Color.lerp(Colors.black, highlightColor, 0.18)!.withOpacity(0.65),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.65],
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
                        left: 24,
                        right: 24,
                        bottom: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "DESTACADO",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Color.lerp(Colors.white, highlightColor, 0.5),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.app.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: const [Shadow(color: Colors.black87, offset: Offset(1, 1), blurRadius: 10)],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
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
                                    "Abrir",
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
                      if (_items.length > 1)
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: Row(
                            children: [
                              for (int i = 0; i < _items.length; i++)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  width: i == _index ? 18 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: i == _index ? Color.lerp(Colors.white, highlightColor, 0.4) : Colors.white38,
                                    borderRadius: BorderRadius.circular(3),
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
        ),
      ),
    );
  }
}

class _FeaturedItem {
  final App app;
  final ImageProvider image;

  _FeaturedItem(this.app, this.image);
}
