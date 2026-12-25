import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

/// Tarjeta de Ajustes con borde/resplandor en el color de tema al enfocarla,
/// para que los menúes y botones de Ajustes se sientan parte del mismo
/// sistema visual que las tarjetas de apps y el banner destacado.
class SettingsCardTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onPressed;
  final bool autofocus;

  const SettingsCardTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onPressed,
    this.autofocus = false,
  });

  @override
  State<SettingsCardTile> createState() => _SettingsCardTileState();
}

class _SettingsCardTileState extends State<SettingsCardTile> {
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

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);
    final bool highlighted = _hasFocus && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          autofocus: widget.autofocus,
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashColor: accent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          onTap: widget.onPressed,
          onFocusChange: (focused) => setState(() => _hasFocus = focused),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF151922),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: highlighted ? accent : Colors.white.withOpacity(0.07),
                width: highlighted ? 2 : 1,
              ),
              boxShadow: highlighted
                  ? [BoxShadow(color: accent.withOpacity(0.45), blurRadius: 18, spreadRadius: 1)]
                  : null,
            ),
            child: Row(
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
                if (widget.trailing != null) ...[
                  const SizedBox(width: 12),
                  widget.trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Variante de [SettingsCardTile] para una preferencia on/off.
class SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool autofocus;

  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return SettingsCardTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      autofocus: autofocus,
      onPressed: () => onChanged(!value),
      trailing: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 46,
        height: 26,
        padding: const EdgeInsets.all(3),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? accent : Colors.white24,
          borderRadius: BorderRadius.circular(13),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: SizedBox(width: 20, height: 20),
        ),
      ),
    );
  }
}

/// Variante de [SettingsCardTile] para una entrada de navegación simple.
class SettingsNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onPressed;
  final bool autofocus;

  const SettingsNavTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onPressed,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) => SettingsCardTile(
        icon: icon,
        title: title,
        subtitle: subtitle,
        autofocus: autofocus,
        onPressed: onPressed,
        trailing: const Icon(Symbols.chevron_right_rounded, color: Colors.white38, size: 20),
      );
}
