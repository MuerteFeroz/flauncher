/*
 * FLauncher
 * Copyright (C) 2021  Oscar Rojas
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

import 'dart:typed_data';

import 'package:flauncher/models/tv_channel.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Filas de contenido real ("Continuar viendo" + canales de apps como
/// Netflix/YouTube) tomadas del sistema de Canales de Android TV. Si ninguna
/// app instalada publicó nada en este dispositivo, no se muestra nada.
class TvChannelsSection extends StatefulWidget {
  final AppsService appsService;

  const TvChannelsSection({super.key, required this.appsService});

  @override
  State<TvChannelsSection> createState() => _TvChannelsSectionState();
}

class _TvChannelsSectionState extends State<TvChannelsSection> {
  List<TvProgram> _watchNext = const [];
  List<TvChannel> _channels = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      widget.appsService.getWatchNextPrograms(),
      widget.appsService.getTvChannels(),
    ]);

    if (!mounted) return;
    setState(() {
      _watchNext = results[0] as List<TvProgram>;
      _channels = results[1] as List<TvChannel>;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || (_watchNext.isEmpty && _channels.isEmpty)) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_watchNext.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _TvProgramRow(
              title: "Continuar viendo",
              programs: _watchNext,
              appsService: widget.appsService,
            ),
          ),
        for (final channel in _channels)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _TvProgramRow(
              title: channel.displayName,
              programs: channel.programs,
              appsService: widget.appsService,
            ),
          ),
      ],
    );
  }
}

class _TvProgramRow extends StatelessWidget {
  final String title;
  final List<TvProgram> programs;
  final AppsService appsService;

  const _TvProgramRow({required this.title, required this.programs, required this.appsService});

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 22,
                decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      shadows: const [Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 8)],
                    ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            scrollDirection: Axis.horizontal,
            itemCount: programs.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _TvProgramCard(program: programs[index], appsService: appsService),
            ),
          ),
        ),
      ],
    );
  }
}

class _TvProgramCard extends StatefulWidget {
  final TvProgram program;
  final AppsService appsService;

  const _TvProgramCard({required this.program, required this.appsService});

  @override
  State<_TvProgramCard> createState() => _TvProgramCardState();
}

class _TvProgramCardState extends State<_TvProgramCard> {
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    super.dispose();
  }

  void _onHighlightModeChanged(FocusHighlightMode _) => setState(() {});

  /// Recorre todos los scrollables ancestros (el ListView horizontal de la
  /// fila y, por encima, el de la página) para que la tarjeta enfocada quede
  /// completamente visible en ambos, no solo en el más cercano.
  static void _ensureVisible(BuildContext context) {
    RenderObject? targetRenderObject;
    BuildContext current = context;
    ScrollableState? scrollable = Scrollable.maybeOf(current);

    while (scrollable != null) {
      final bool isHorizontal = axisDirectionToAxis(scrollable.axisDirection) == Axis.horizontal;
      final RenderObject object = current.findRenderObject()!;

      scrollable.position.ensureVisible(
        object,
        alignment: isHorizontal ? 16 / scrollable.position.viewportDimension : 0.5,
        curve: Curves.easeInOut,
        duration: Duration(milliseconds: isHorizontal ? 220 : 100),
        targetRenderObject: targetRenderObject,
      );

      targetRenderObject ??= context.findRenderObject();
      current = scrollable.context;
      scrollable = Scrollable.maybeOf(current);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);
    final bool highlighted = _hasFocus && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    return SizedBox(
      width: 280,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          onTap: () => widget.appsService.launchProgram(widget.program),
          onFocusChange: (focused) {
            setState(() => _hasFocus = focused);
            if (focused) {
              // Igual que en AppCard: sin este recorrido manual, al enfocar
              // una tarjeta aquí solo se desplaza el ListView horizontal de
              // la propia fila, nunca la página. La fila entera puede quedar
              // a medias entre el banner y la siguiente sección.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) _ensureVisible(context);
              });
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: highlighted ? accent : Colors.transparent,
                width: 3,
              ),
              boxShadow: FProFocusGlow.of(active: highlighted, color: accent, blurRadius: 16, opacity: 0.6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: const Color(0xFF151922)),
                    FutureBuilder<Uint8List>(
                      future: widget.appsService.getProgramPoster(widget.program.posterArtUri),
                      builder: (context, snapshot) {
                        if (snapshot.data == null || snapshot.data!.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Image.memory(snapshot.data!, fit: BoxFit.cover);
                      },
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withOpacity(0.75)],
                          ),
                        ),
                        child: Text(
                          widget.program.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
