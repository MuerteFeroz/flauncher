# FPRO-AUD-001 — Auditoría del sistema de diseño FPro*

Fase 0: línea base y contraste de la auditoría externa de ChatGPT contra el código real.
Ningún código se modificó para producir este documento.

## 0. Entorno y estado del repositorio

- Flutter 3.47.8 (stable) · Dart 3.13.7 · DevTools 2.60.0
- Rama: `master`, working tree limpio al iniciar esta auditoría.
- Último commit: `6f735a5` (extracción de `FProCardDecoration.selectable`).
- El paquete de auditoría enviado a ChatGPT cubría: todo `lib/widgets/fpro/`, `app_card.dart`,
  `featured_banner.dart`, `focus_aware_app_bar.dart`, `focused_app_info_bar.dart`,
  `network_widget.dart`, `settings_card_tile.dart`, `settings_panel_page.dart`,
  `app_colors.dart`, `category_header.dart`. **No** incluía `launcher_section_panel_page.dart`,
  `settings_service.dart`, `focused_app_notifier.dart`, `tv_channels_section.dart` ni los demás
  paneles de Ajustes — varios hallazgos de ChatGPT (p. ej. FPRO-04, FPRO-11, FPRO-12) hablan de
  esos archivos sin haberlos visto directamente; se verifican aquí contra el código real.

### `flutter analyze` (proyecto completo)

```
387 issues found
  - 185 error   (100% en test/, 0 en lib/)
  - 0   warning
  - 199 info    (deprecated_member_use y lints menores, lib/ + test/)
```

`lib/` compila sin errores ni warnings. Todos los errores están en `test/` (ver más abajo).

### `flutter test` — **actualizado tras una primera pasada de arreglo (ver nota al final)**

**El suite de tests no compila en 9 de ~10 archivos.** La causa inicial parecía ser que
`test/mocks.mocks.dart` (generado por `build_runner`/mockito) estaba desactualizado respecto a
`lib/providers/apps_service.dart`. Se regeneró (`dart run build_runner build
--delete-conflicting-outputs`) y se corrigieron dos defectos mecánicos en `test/mocks.dart`
(imports faltantes de `App`/`Category`, y `fakeCategory()` usando nombres de parámetro del
constructor de `Category` que ya no existen: `_sectionType`/`_rowHeight` en vez de
`type`/`rowHeight`). Esto bajó el conteo de errores de 185 a 180 — es decir, **no era el problema
real**.

**La causa real es mucho más grande:** el modelo de datos de categorías/apps se refactorizó en
algún momento (`AppsService.categories` hoy devuelve `List<Category>` con las apps ya anidadas en
`category.applications`) y gran parte del suite de tests quedó escrito contra la API **anterior**
a ese refactor: `appsService.categoriesWithApps` devolviendo una lista de pares
`CategoryWithApps(categoria, [apps])` — un tipo que ya no existe en `lib/`. Coincide con el commit
`c2f3ce2 [WIP] Unify categories and spacers settings pages`, que aparenta haber quedado a medio
terminar. Afecta a 9 de los ~10 archivos de test (`flauncher_test.dart`,
`providers/apps_service_test.dart`, `widgets/settings/category_panel_page_test.dart`,
`widgets/settings/categories_panel_page_test.dart`, `widgets/application_info_panel_test.dart`,
`widgets/color_helpers_test.dart`, `widgets/settings/applications_panel_page_test.dart`,
`widgets/settings/settings_panel_page_test.dart`, `database_test.dart`), con 180 errores de
compilación en total — no es mecánico, es reescribir la intención de cada test contra el
comportamiento actual.

Resultado de `flutter test` (antes del arreglo mecánico): **14 passed, 17 failed**.

**Decisión del usuario (2026-12-26):** no se va a reescribir todo el suite ahora — es un trabajo
de varias horas, independiente del encargo de ChatGPT. Queda documentado como deuda técnica
conocida y se sigue a Fase 1. Lo único que se dejó arreglado y commiteado es la regeneración de
mocks + los dos defectos mecánicos de `test/mocks.dart` (no rompen nada, son estrictamente una
mejora, aunque no alcanzan para que el suite compile).

**Conclusión de línea base, actualizada:** no hay una suite de tests verde ni parcialmente verde
contra la que comparar para las fases siguientes. Toda verificación de FPro* sigue dependiendo de
la verificación manual en el dispositivo real, como se viene haciendo. Retomar este punto
requiere presupuestar aparte una sesión dedicada a portar el suite al modelo de datos actual.

## 1. Inventario de componentes FPro* y consumidores reales

| Componente | Consumidores (fuera de `fpro/`) |
|---|---|
| `FProFocusGlow` | `app_card.dart`, `highlight_color_dialog.dart`, `home_screen_panel_page.dart`, `launcher_section_panel_page.dart` (3 usos) |
| `FProFocusBorder` | `app_card.dart`, `featured_banner.dart`, `tv_channels_section.dart` |
| `FProCardDecoration` | `category_container_common.dart`, `confirm_dialog.dart`, `applications_panel_page.dart`, `home_screen_panel_page.dart`, `launcher_section_panel_page.dart`, `launcher_sections_panel_page.dart`, `settings_card_tile.dart`, `settings_segmented_tile.dart` |
| `FProIconButton` | `applications_panel_page.dart`, `launcher_section_panel_page.dart`, `launcher_sections_panel_page.dart` |
| `FProIconBadge` | `home_screen_panel_page.dart`, `settings_card_tile.dart`, `settings_segmented_tile.dart` |
| `FProColorSwatch` | `highlight_color_dialog.dart`, `launcher_section_panel_page.dart` |
| `FProActionButton` | `confirm_dialog.dart`, `launcher_section_panel_page.dart` |

Esto es más consumidores de los que vio ChatGPT. Cualquier cambio de API en Fase 2 tiene que
repasar esta lista completa, no solo los archivos del paquete de auditoría.

**Decoraciones de foco fuera de FPro* (no vistas por ChatGPT):**
- `highlight_color_dialog.dart:95-99` y `gradient_panel_page.dart:110-114`: swatches circulares de
  "vista previa" con `BoxShadow` manual (no usan `FProColorSwatch` porque no son seleccionables,
  solo decorativos). Distinto propósito, no es duplicación real.
- `app_card.dart:160-167`: oscurecimiento de tarjetas no enfocadas (`AnimatedOpacity` con
  `Container(color: Colors.black)`), ad-hoc, no es parte de FPro* ni lo pretende.

## 2. Contraste hallazgo por hallazgo

Leyenda: **Confirmado** (verificado leyendo el código actual) · **Reproducido** (con test/build) ·
**Riesgo potencial** (el código lo permite, no verificado en runtime) · **Ya corregido** ·
**No aplicable** · **Requiere más información**.

### FPRO-01 — Halo duplicado en AppCard — **Confirmado, pero no como lo describe ChatGPT**

Código real (`app_card.dart:109-186`, post `3926419`):
- Halo exterior: `BoxDecoration` en el `AnimatedContainer` que envuelve el `Material`, con
  `boxShadow: FProFocusGlow.of(...)` y **sin `border`**. No clippeado. Correcto.
- Dentro del `Stack` (que SÍ está clippeado por `Material(clipBehavior: Clip.antiAlias)`), un
  `Container` con `FProFocusBorder.of(active: true, color: accent, blurRadius: 26, spreadRadius: 0)`
  — es decir, un borde **más** un `boxShadow` interno.

Lo que ChatGPT llama "segundo halo que se superpone al contenido" no es del todo preciso: el
`boxShadow` de ese `FProFocusBorder.of` interno se pinta hacia *afuera* del `Container`, pero como
ese `Container` está dentro del `Material` clippeado, ese shadow queda cortado por el clip
redondeado — en la práctica es trabajo de layout desperdiciado, no un halo visible duplicado.

**El problema real es otro:** el `border` de 2dp (blanco, por nuestro cambio de `3926419`) se
pinta encima del `Stack`, es decir, **sobre los 2dp exteriores de la imagen del logo/banner**, no
al lado. Con `blurRadius: 26` además calculando un shadow que nunca se ve, es render innecesario
en cada frame con foco activo.

**Veredicto:** confirmado que hay una composición subóptima — no el "doble halo de color" que
describe el documento, sino (a) un borde que tapa 2dp del arte original y (b) un `boxShadow`
calculado y pintado que el clip descarta sin uso. Ambos son arreglables con la idea de fondo de
ChatGPT (separar halo/recorte/borde en capas con roles claros), pero el fix concreto es distinto
al que el documento sugiere literalmente.

### FPRO-02 — Separar foco y animación — **Parcialmente ya corregido, matiz importante**

El toggle "Resaltar la app enfocada con el mando" (`appHighlightAnimationEnabled`,
`remote_control_panel_page.dart:49-50`) controla **solo** el borde blanco interior
(`Selector<SettingsService, bool>` en `app_card.dart:174`). El halo exterior
(`FProFocusGlow.of(active: shouldHighlight, ...)`, línea 123) **no** depende de esa preferencia:
se ve siempre que hay foco, esté la animación activada o no.

Esto ya cumple el principio que pide ChatGPT ("desactivar animaciones nunca debe impedir
identificar el elemento enfocado"): con el toggle apagado, la tarjeta sigue mostrando el halo de
color de categoría. **Pero** el subtítulo del toggle dice literalmente "Resaltar la app enfocada
con el mando", y con el toggle apagado la app enfocada *sigue* resaltada (por el halo) — el
nombre/descripción del ajuste no describe su comportamiento real. Es un defecto de claridad de
UX/copy, no de accesibilidad del foco.

**Veredicto:** el riesgo de "foco invisible sin animación" que señala ChatGPT **no existe hoy en
AppCard**. Lo que sí hay es una descripción de preferencia desalineada con su efecto real. Prioridad
baja, arreglo de una línea (ajustar el subtítulo, o renombrar la preferencia a algo como "Borde de
foco adicional").
No se verificó si el mismo patrón (glow siempre visible, borde condicionado al toggle) se
respeta en `featured_banner.dart` y `tv_channels_section.dart`, que también usan
`FProFocusBorder` — **requiere más información**.

### FPRO-03 — Condiciones de carrera en FeaturedBanner — **Confirmado (riesgo potencial real)**

`_loadApps()` y `_loadContinuing()` (`featured_banner.dart:128-178`) son `Future<void> async`,
escriben a `_appItems`/`_continuingItems` y llaman `_rebuildItems()` al final, con un único guard
`if (!mounted) return`. No hay token de generación ni invalidación de solicitudes obsoletas.
`_maybeReloadApps()` solo deduplica por `_loadedAppsKey` (evita relanzar si la lista de candidatos
no cambió), pero si cambia dos veces seguido rápido (p. ej. el usuario edita Favoritos dos veces
en poco tiempo), nada impide que la carga más vieja, si tarda más (red/decodificación de imagen
más lenta), sobrescriba el resultado de la más nueva al terminar después.

**Veredicto confirmado mediante lectura de código** (no reproducido con un test que fuerce el
timing). Fix propuesto por ChatGPT (token de generación) es razonable y de bajo riesgo.

### FPRO-04 — Selección vs. foco en `FProCardDecoration.selectable` — **Verificado en dispositivo: no es un problema real**

Código actual (post `6f735a5`):
```dart
border: Border.all(
  color: selected ? accent : (hasFocus ? Colors.white : Colors.white.withOpacity(0.12)),
  width: selected ? 1.4 : (hasFocus ? 2 : 1),
),
boxShadow: FProFocusGlow.of(active: hasFocus, color: accent, opacity: glowOpacity),
```
El halo (`boxShadow`) ya depende solo de `hasFocus`, no de `selected` — es decir, un chip
seleccionado que además recibe foco **sí** muestra el halo (no está bloqueado).

**Verificación en el dispositivo real** (Secciones → Modificar sección → Distribución, con "Fila"
seleccionado y foco navegado hasta él con el mando): el estado "seleccionado + enfocado" se ve
claramente distinto de "solo seleccionado" — el halo de `FProFocusGlow` añade un resplandor difuso
alrededor de toda la tarjeta que no está presente en el chip "Alfabético" (seleccionado, sin foco),
visible incluso en una captura de pantalla a resolución de TV. La preocupación original de ChatGPT
("¿se distingue bien a 3 metros?") no se sostiene: el halo es sustancialmente más visible que el
simple borde de acento. **Cerrado sin cambio de código.**

### FPRO-05 — Robustez de scroll/`_ensureVisibleLeftAnchored` — **Revisado, sin hallazgo**

Se leyó el cuerpo completo de `_ensureVisibleLeftAnchored` (`app_card.dart:333-361`). El guard de
`context.mounted` en el `addPostFrameCallback` que lo llama ya está presente, consistente con lo
que pide ChatGPT. Los casos límite (primera/última tarjeta) no requieren lógica propia: delegan en
`ScrollPosition.ensureVisible`, que ya clampea internamente contra los extremos de scroll — no hay
nada que este código deba hacer de más ahí. **Sin cambios necesarios.**

### FPRO-06 — Contraste en `FProActionButton` — **Confirmado e implementado**

`FProActionButton` usaba `Colors.white` fijo para el texto sobre `widget.color` cuando
`filled: true`, sin cálculo de luminancia. **Confirmado con los colores reales que usa la app**
(`confirm_dialog.dart`, `launcher_section_panel_page.dart`): el botón "Guardar"
(`Colors.greenAccent[700]`, `0xFF00C853`) tiene un contraste texto-blanco-sobre-verde de ~2.2:1,
muy por debajo del mínimo AA (4.5:1 texto normal, 3:1 texto grande); el botón de confirmación rojo
(`Colors.red[400]`) da ~3.6:1, también insuficiente para texto normal. **Implementado**: el color
de texto ahora se decide con `ThemeData.estimateBrightnessForColor(widget.color)` (el mismo
criterio de luminancia que usa Flutter/Material), eligiendo negro o blanco según el fondo.
Verificado en el dispositivo: el botón "Guardar" ahora muestra texto oscuro claramente legible
sobre el verde.

### FPRO-08 — `FocusHighlightMode.traditional` — **Confirmado parcialmente; corrección a lo dicho antes**

Corrección a esta misma línea base: `AppCard._shouldHighlight` (`app_card.dart:363-366`) **sí**
chequea `FocusManager.instance.highlightMode == FocusHighlightMode.traditional` — la afirmación
anterior de que "AppCard no lo chequea" era incorrecta. Confirmado que `FProIconButton`,
`FProColorSwatch` y `FProActionButton` **no** lo chequean (solo usan `_hasFocus` crudo), a
diferencia de `SettingsCardTile` y `AppCard`, que sí lo hacen.

**Decisión: no se implementa.** FLauncherPro es un launcher 100% mando — no hay mouse ni touch
reales en una TV Box, así que `FocusHighlightMode.traditional` está activo de forma permanente en
la práctica. Añadir el chequeo a los tres widgets restantes no cambia nada visible hoy y sí añade
una dependencia nueva a `FocusManager` en widgets que no la necesitan — exactamente el tipo de
"corrección para un escenario que no puede pasar" que el plan pide evitar. Si en el futuro se
soporta un modo con mouse/touch real, se revisita entonces.

### FPRO-11 — Coherencia del color de categoría — **Confirmado, el más claro de todos**

`FocusedAppInfoBar` (`focused_app_info_bar.dart:16,81`) pinta el punto de color junto al nombre de
categoría con `context.select<SettingsService, Color>((s) => s.highlightColor)` — el **acento de
tema**, no `CategoryHeader.accentFor(category)`. Si "Streaming" tiene color rosa configurado, el
punto en la barra superior se ve del color de tema (p. ej. azul), no rosa. Esto es exactamente el
ejemplo que da ChatGPT, y es 100% reproducible con cualquier categoría con color propio.

Causa raíz: `FocusedAppNotifier.show()` se llama desde `app_card.dart:153` solo con
`widget.category.name` (`String`), no con la `Category` completa ni su accent ya resuelto — el
bar de arriba no tiene forma de conocer el color de categoría aunque quisiera. Para arreglarlo,
`FocusedAppNotifier` necesita guardar el accent resuelto (o la `Category`), no solo su nombre.

También confirmado: `CategoryHeader.accentFor` resuelve los colores por defecto indexando por
`category.name` (string literal) en dos mapas (`themeDefaultAccents()[name]`,
`defaultAccentByName[name]`). Si el usuario renombra una categoría ("Streaming" → "Series"),
pierde su color de acento por defecto (aunque un color explícito guardado en `category.color`
seguiría aplicando normalmente). Riesgo real pero de severidad baja — no se pierde nada si el
usuario ya fijó un color manualmente.

### FPRO-12 — Integrar la barra superior — **Ya parcialmente corregido**

El botón de Ajustes en `focus_aware_app_bar.dart` sigue siendo un `IconButton` estándar de
Flutter, no una variante FPro* — correcto que ChatGPT lo señale. En el retoque de hoy
(commit `bc62a8c`) ya se igualó su tamaño/área de foco al ícono de red, pero sigue sin componer
`FProFocusGlow`/halo. Confirmado como pendiente real, baja complejidad.

### FPRO-13 — Bug de fecha/hora — **No pude confirmar el comentario citado**

Busqué en `date_time_widget.dart` y `focus_aware_app_bar.dart` cualquier comentario que describa
"al ocultar la fecha desaparece la hora" — no existe tal comentario en el código actual. Puede ser
que ChatGPT lo haya inferido o alucinado. **Lo que sí es cierto, y es un riesgo real:** en
`focus_aware_app_bar.dart`, los dos `DateTimeWidget` (fecha y hora) se incluyen condicionalmente
en una lista de hijos de `Row` (`if (...) Flexible(child: DateTimeWidget(...))`) sin `Key` propia.
Sin key, al ocultar la fecha, Flutter reconcilia por posición: el widget de la hora pasa de índice
1 a índice 0 y Flutter puede remontar su `State` (reiniciando su `Timer` interno) en vez de
reusarlo. Esto podría causar un parpadeo/reset momentáneo de la hora al cambiar la preferencia de
fecha, pero no "duplicación" ni "desaparición" permanente. **Requiere más información**: reproducir
en vivo cambiando la preferencia desde Ajustes y observar si hay parpadeo real.

### Resto (FPRO-07, 09, 10, 14, 15) — **Requieren más información**

No se investigaron a fondo en esta pasada de línea base (serían varias horas más de lectura:
tokens/normalización de API es un rediseño, no una verificación; KeepAlive/caché de imágenes y
rebuilds necesitan DevTools en el dispositivo real, no solo lectura de código; i18n requiere un
grep sistemático de strings hardcodeadas en los ~45 archivos de widgets). Se abordan en el plan
de Fase 1+ como corresponda, con su propio paso de verificación antes de tocar código.

## 3. Hallazgos adicionales no mencionados por ChatGPT

- **El suite de tests no compila** (ver §0) — bloquea cualquier estrategia de pruebas para las
  fases siguientes hasta regenerar `test/mocks.mocks.dart` y revisar las migraciones de BD.
- **`blurRadius: 26` desperdiciado** en el borde interior de `AppCard` (parte de FPRO-01 arriba):
  trabajo de render en cada frame con foco que el `clipBehavior` del `Material` descarta sin que
  se vea. Micro-optimización, pero gratis de arreglar junto con FPRO-01.
- **Descripción de preferencia desalineada con su efecto real** (`appHighlightAnimationEnabled`,
  ver FPRO-02) — nadie lo pidió, pero es confuso para el usuario tal cual está hoy.

## 4. Dependencias entre tareas

- FPRO-07 (tokens) y la normalización de API **deben** ir antes de `FProFocusFrame` (Fase 2): sin
  tokens compartidos, el nuevo widget heredaría los mismos números mágicos dispersos.
- FPRO-01 (composición de AppCard) **debe** resolverse antes de migrar `AppCard` a
  `FProFocusFrame`, para no mezclar un rediseño de composición con una migración de API en el
  mismo cambio.
- FPRO-11 (accent de categoría en la barra) depende de que `FocusedAppNotifier` cargue el accent
  resuelto, no solo el nombre — es un cambio de contrato pequeño pero toca tres archivos
  (`focused_app_notifier.dart`, `app_card.dart`, `focused_app_info_bar.dart`).
  También aplicaría a `FeaturedBanner`/`TvChannelsSection` si se quiere coherencia total ahí.
- Regenerar `test/mocks.mocks.dart` **debe** ir antes de escribir ningún widget test nuevo para
  las fases 1+ (si no, los tests nuevos tampoco van a compilar).

## 5. Estimación de complejidad y riesgo de regresión por fase

| Fase | Complejidad | Riesgo de regresión | Notas |
|---|---|---|---|
| Fase 1 (funcional/visual prioritaria) | Media | Bajo-medio | FPRO-01/02/11 son cambios localizados y verificables visualmente en el dispositivo real, como ya veníamos haciendo. FPRO-03 (carrera) es lógica pura, bajo riesgo si se prueba con cambios rápidos repetidos. |
| Fase 2 (tokens + `FProFocusFrame`) | Alta | Medio | Tocar la API de 7 componentes con consumidores en ~15 archivos. Requiere migrar uno por uno y re-verificar cada consumidor visualmente, no solo compilar. |
| Fase 3 (refinamiento visual) | Media | Bajo | Son ajustes de valores (escala, opacidad), reversibles y fáciles de comparar antes/después. |
| Fase 4 (rendimiento/robustez) | Alta | Medio-alto | Necesita DevTools en el TV Box real, no solo debug build. Cambios de ciclo de vida (KeepAlive, caché) son los que más fácil rompen algo si no se miden bien. |
| Fase 5 (personalización avanzada) | Alta | Medio | Nueva superficie de preferencias persistentes — requiere diseño de migración de `SettingsService` antes de tocar nada. |

## 6. Matriz de seguimiento

| ID | Estado |
|---|---|
| FPRO-01 | **Implementado y validado en dispositivo** (commit `0ff4cef`) — borde fuera del Material, con gutter de 2px |
| FPRO-02 | **Implementado y validado en dispositivo** (commit `0ff4cef`) — copy del subtítulo actualizado |
| FPRO-03 | **Implementado** (commit `0ff4cef`) — token de generación en `_loadApps`; no reproducible visualmente, solo verificado por lectura de código |
| FPRO-04 | **Verificado en dispositivo: no es un problema real** — cerrado sin cambio |
| FPRO-05 | **Revisado, sin hallazgo** — delega correctamente en `ensureVisible` |
| FPRO-06 | **Implementado y validado en dispositivo** (commit `a7f3451`) — color de texto por luminancia |
| FPRO-07 | **Implementado** (commits `d9eebe2` y `db14da3`): parte 1 extrajo los tokens a `fpro_tokens.dart`; parte 2 creó `FProFocusFrame` y migró `FProIconButton`, `FProColorSwatch`, `FProActionButton` y los selectores de chip/distribución de Secciones, que repetían el mismo patrón InkWell+hasFocus+AnimatedContainer cada uno por su cuenta. Verificado en el dispositivo: render idéntico. **Fuera de alcance a propósito**: `AppCard` y `SettingsCardTile` no se migraron — su estructura (imagen+Stack con escala, o el chequeo de `FocusHighlightMode.traditional`) difiere lo suficiente como para que forzarlos en el wrapper fuera un rediseño, no una unificación de un patrón ya idéntico |
| FPRO-08 | **Decisión: no implementar** — irrelevante en un launcher 100% mando; corrige afirmación errónea sobre AppCard |
| FPRO-09 | **Parcialmente implementado** (commit `3e2abb7`): se cachea `getAppIcon`/`getAppBanner` por paquete en `AppsService` (no había ninguna memoria; cada pedido volvía a decodificar el Drawable vía canal de plataforma), invalidado en `PACKAGE_CHANGED`/`PACKAGE_REMOVED`. Medido con DevTools: esto no era la causa principal del jank de foco |
| FPRO-10 | **Investigado con DevTools (profile build) en el dispositivo real; fix parcial aplicado (RepaintBoundary), resto dejado como está por decisión explícita** — navegar con el mando entre tarjetas cuesta ~30ms de Raster por frame (sobre un presupuesto de 16ms a 60fps), con el Build de la tarjeta en ~5ms: el costo real está casi todo en repintar (sombra + resplandor de foco de `AppCard`), no en reconstruir widgets como sugería la hipótesis original. Se añadió `RepaintBoundary` por tarjeta (commit `3e2abb7`, buena práctica de Flutter sin costo ni cambio visual, aunque medido no bajó el Raster de forma apreciable). Se armaron y midieron 3 variantes del resplandor/elevación de foco, sin commitear ninguna: **A** (actual: `elevation: 16` + resplandor `blur 18/opacity 0.4`) ~28-37ms de Raster; **B** (`elevation: 0`, mismo resplandor) ~24-25ms; **C** (`elevation: 0` + resplandor `blur 10/opacity 0.5`) ~17-28ms según el frame. Ninguna variante elimina el jank del todo en este Mali débil (incluso C supera el presupuesto en el frame más pesado de cada transición). Visualmente A y B son indistinguibles (la sombra de `Material` ya se perdía contra el fondo oscuro); C tiene un halo visiblemente más ceñido pero sigue siendo claramente reconocible. **Decisión del usuario: dejar la variante A (actual), sin cambios** — el jank restante queda documentado como límite conocido del hardware, no como algo pendiente de arreglar |
| FPRO-11 | **Implementado y validado en dispositivo** (commit `0ff4cef`) — el punto de color de la barra superior ya usa el acento real de la categoría |
| FPRO-12 | **Implementado y validado en dispositivo** (commit `0ff4cef`) — el botón de Ajustes ahora compone `FProFocusGlow` |
| FPRO-13 | **Hallazgo adicional corregido de paso** (commit `0ff4cef`) — se encontró el comentario TODO citado por ChatGPT (estaba en inglés, no en español, por eso no apareció en la primera búsqueda); se añadieron `Key`s fijas a los `Flexible` de fecha/hora para evitar la reconciliación por posición que causaba el remonte del reloj |
| FPRO-14 | **Implementado**: grep sistemático de strings hardcodeadas en los widgets de Ajustes/Secciones/Pantalla de inicio (lo que ChatGPT señalaba como "i18n"). Se encontraron ~45 strings de UI (`title`/`subtitle`/`label`/`Text(...)`) escritas directamente en español en las pantallas agregadas por este fork (`settings_panel_page.dart`, `appearance_panel_page.dart`, `home_screen_panel_page.dart`, `remote_control_panel_page.dart`, `status_bar_panel_page.dart`, `highlight_color_dialog.dart`, `launcher_section_panel_page.dart`, `tv_channels_section.dart`, `gradient_panel_page.dart`, `app_card.dart`), que nunca se integraron al sistema `AppLocalizations`/ARB ya existente en el proyecto original — por eso la app mostraba estas pantallas en español aun con el dispositivo en inglés. Se agregaron ~45 claves nuevas a `app_es.arb`/`app_en.arb` y se reemplazaron los literales por `localizations.xxx`. De paso se corrigió un bug real: la clave `row` ya existente tenía el valor sin traducir `"Row"` en `app_es.arb` (ahora `"Fila"`), y el selector de Fila/Cuadrícula de Secciones ni siquiera usaba esa clave (tenía su propio literal "Fila"/"Cuadrícula" hardcodeado). Verificado en el dispositivo real: Ajustes, Apariencia, Tema de color, Pantalla de inicio y Modificar sección, render idéntico al original. **Fuera de alcance a propósito**: los nombres de los 4 gradientes nuevos (`gradients.dart`) quedan en español sin traducir, consistente con que los 10 gradientes originales de FLauncher tampoco se traducen (nombres propios tipo "Great Whale", nunca pasaron por el sistema de localización) — traducirlos sería un cambio de diseño nuevo, no una corrección de un gap de i18n existente |
| FPRO-15 | Ver FPRO-14 — ChatGPT los agrupó bajo un mismo señalamiento de i18n ("requiere un grep sistemático de strings hardcodeadas"); no hay descripción individual distinta en el documento de auditoría original para separarlos, así que se investigaron y resolvieron juntos |

## 7. Lo que NO voy a implementar del documento, y por qué

- **`FProFocusFrame` con escala/elevación integradas** (Fase 2): de acuerdo con crear una
  abstracción compartida para componer halo+borde+recorte, en desacuerdo con que absorba también
  la escala y la elevación por defecto — eso ya varía mucho entre AppCard (escala 1.15 + elevación
  16) y el banner (sin escala). Mejor que la escala/elevación quede como parámetro opcional que
  cada familia visual decide, no un comportamiento "de fábrica" del frame.
- **Perfiles de foco personalizables (Fase 5) antes de tiempo**: coincido en dejarlo para el final;
  no tiene sentido diseñar "Minimalista/Premium/Intenso" antes de que los valores base (Fase 3)
  estén validados en el dispositivo real.
- **golden tests**: de acuerdo con la reserva del propio documento ("no depender exclusivamente");
  dado que hoy ni siquiera el suite normal compila, el orden correcto es arreglar eso primero.

## 8. Decisiones que necesitan tu aprobación antes de Fase 1

1. **¿Arreglamos primero `test/mocks.mocks.dart` y las migraciones de BD** (trabajo previo, fuera
   del documento de ChatGPT pero bloqueante para testear en serio) **o seguimos verificando todo
   a mano en el dispositivo real**, como hicimos hasta ahora, y dejamos los tests para más adelante?
2. **FPRO-01**: ¿implemento el fix real que identifiqué (border fuera del área de imagen /
   eliminar el `boxShadow` interior desperdiciado) en vez del que describe literalmente el
   documento (que asume un "segundo halo visible" que en realidad el clip ya oculta)?
2. **FPRO-02**: ¿el matiz es solo arreglar el subtítulo de la preferencia, o también renombrarla
   (`appHighlightAnimationEnabled` → algo como `appFocusBorderEnabled`), aceptando el costo de
   mantener compatibilidad con el valor guardado?
3. **FPRO-11**: confirmo que esto es el hallazgo de mayor valor/menor riesgo de toda la lista.
   ¿Lo prioritizo primero, antes que FPRO-01?
4. **Alcance de Fase 1**: ¿la arranco ya con FPRO-01/02/03/11/12 (los que pude confirmar con
   evidencia sólida), dejando FPRO-04/05/06/08/13 para una Fase 1-bis después de verificarlos en
   el dispositivo real, en vez de intentar las 10 en un solo bloque?
