import 'dart:async';
import 'dart:typed_data';

import 'package:flauncher/providers/apps_service.dart';
import 'package:flutter/material.dart';

import '../models/app.dart';
import '../models/category.dart';

/// Banner destacado, rotando entre los banners reales (Android TV) de las
/// apps de la categoría "Favoritos", al estilo del carrusel superior del
/// menú nativo del TV box.
class FeaturedBanner extends StatefulWidget {
  final AppsService appsService;

  const FeaturedBanner({super.key, required this.appsService});

  @override
  State<FeaturedBanner> createState() => _FeaturedBannerState();
}

class _FeaturedBannerState extends State<FeaturedBanner> {
  static const Duration _rotationInterval = Duration(seconds: 7);
  static const Duration _crossfadeDuration = Duration(milliseconds: 900);

  final Map<String, Uint8List?> _bannerCache = {};

  Timer? _timer;
  int _index = 0;
  List<_FeaturedItem> _items = [];
  String _loadedKey = "";

  @override
  void initState() {
    super.initState();
    _maybeReload();
  }

  @override
  void didUpdateWidget(covariant FeaturedBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeReload();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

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

    _timer?.cancel();
    if (_items.length > 1) {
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

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const SizedBox.shrink();
    }

    final item = _items[_index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 21 / 7,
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
                      colors: [Colors.black.withOpacity(0.55), Colors.transparent],
                      stops: const [0.0, 0.6],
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
                      colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                      stops: const [0.55, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "DESTACADO",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.app.name,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        shadows: const [Shadow(color: Colors.black87, offset: Offset(1, 1), blurRadius: 10)],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            "Abrir",
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Colors.black,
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
                            color: i == _index ? Colors.white : Colors.white38,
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
    );
  }
}

class _FeaturedItem {
  final App app;
  final ImageProvider image;

  _FeaturedItem(this.app, this.image);
}
