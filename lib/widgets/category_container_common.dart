import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/fpro/fpro_focus_glow.dart';
import 'package:flauncher/widgets/settings/launcher_sections_panel_page.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/generated/app_localizations.dart';

import 'ensure_visible.dart';

Widget categoryContainerEmptyState(BuildContext context) {
  return SizedBox(
    height: 110,
    child: EnsureVisible(
      // This specific alignment value is not only
      // to center the focused card in the row while
      // scrolling, but to prevent the topmost category
      // title to be hidden by the content above it when
      // scrolling from the app bar. How it relates to this,
      // I don't know
      alignment: 0.5,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: _EmptyCategoryCard(),
          ),
        ),
      ),
    ),
  );
}

/// Tarjeta de sección vacía con el mismo estilo "pro" (fondo oscuro, borde
/// sutil) del resto del launcher, en vez del `Card` genérico de Material
/// anterior, con un icono y una pista de qué hacer en lugar de solo un
/// texto plano.
class _EmptyCategoryCard extends StatefulWidget {
  @override
  State<_EmptyCategoryCard> createState() => _EmptyCategoryCardState();
}

class _EmptyCategoryCardState extends State<_EmptyCategoryCard> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;
    final Color accent = context.select<SettingsService, Color>((s) => s.highlightColor);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 170),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: const Color(0xFF151922),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _hasFocus ? accent : Colors.white.withOpacity(0.12),
          width: _hasFocus ? 2 : 1,
        ),
        boxShadow: FProFocusGlow.of(active: _hasFocus, color: accent, blurRadius: 18, opacity: 0.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          focusColor: Colors.transparent,
          onFocusChange: (focused) => setState(() => _hasFocus = focused),
          onTap: () => showDialog(
            context: context,
            builder: (_) => SettingsPanel(initialRoute: LauncherSectionsPanelPage.routeName),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Symbols.apps_rounded,
                    size: 22,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    localizations.textEmptyCategory,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    localizations.textEmptyCategoryHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.5)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
