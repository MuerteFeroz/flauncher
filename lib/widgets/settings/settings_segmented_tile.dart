import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Tarjeta de Ajustes para elegir una de varias opciones en la misma fila
/// (p. ej. "Pequeño / Mediano / Grande"), con el mismo estilo visual que
/// [SettingsCardTile]. Solo reacciona a Izquierda/Derecha para cambiar la
/// opción elegida, igual que los sliders de "Tema de color", dejando que
/// Arriba/Abajo naveguen normalmente a la tarjeta siguiente/anterior.
class SettingsSegmentedTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool autofocus;

  const SettingsSegmentedTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.autofocus = false,
  });

  @override
  State<SettingsSegmentedTile> createState() => _SettingsSegmentedTileState();
}

class _SettingsSegmentedTileState extends State<SettingsSegmentedTile> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(debugLabel: "segmented-${widget.title}");
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      if (widget.selectedIndex < widget.options.length - 1) {
        widget.onChanged(widget.selectedIndex + 1);
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      if (widget.selectedIndex > 0) {
        widget.onChanged(widget.selectedIndex - 1);
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.select ||
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.gameButtonA) {
      final next = (widget.selectedIndex + 1) % widget.options.length;
      widget.onChanged(next);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);
    final bool hasFocus = _focusNode.hasFocus;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Focus(
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        onKeyEvent: _handleKey,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF151922),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasFocus ? accent : Colors.white.withOpacity(0.07),
              width: hasFocus ? 2 : 1,
            ),
            boxShadow: hasFocus
                ? [BoxShadow(color: accent.withOpacity(0.45), blurRadius: 18, spreadRadius: 1)]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.icon, color: accent, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (widget.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            widget.subtitle!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (int i = 0; i < widget.options.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == widget.selectedIndex ? accent : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.options[i],
                          style: TextStyle(
                            color: i == widget.selectedIndex ? Colors.black : Colors.white70,
                            fontWeight: i == widget.selectedIndex ? FontWeight.w700 : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
