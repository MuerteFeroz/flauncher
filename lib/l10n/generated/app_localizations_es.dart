// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get aboutFlauncher => 'Acerca de FLauncherPro';

  @override
  String get addCategory => 'Agregar categoría';

  @override
  String get addSection => 'Agregar sección';

  @override
  String get alphabetical => 'Alfabético';

  @override
  String get appCardHighlightAnimation => 'Resaltar aplicaciones';

  @override
  String get appInfo => 'Datos de la aplicación';

  @override
  String get appKeyClick => 'Sonido al presionar una tecla';

  @override
  String get applications => 'Aplicaciones';

  @override
  String get autoHideAppBar => 'Ocultar barra de estado automáticamente';

  @override
  String get backButtonAction => 'Acción del botón \'Atrás\'';

  @override
  String get category => 'Categoría';

  @override
  String get categories => 'Categorías';

  @override
  String get color => 'Color';

  @override
  String get columnCount => 'Cantidad de columnas';

  @override
  String get date => 'Fecha';

  @override
  String get dateAndTimeFormat => 'Formato de fecha y hora';

  @override
  String get delete => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get deleteSectionConfirmTitle => '¿Eliminar esta sección?';

  @override
  String deleteSectionConfirmMessage(String name) {
    return 'Se eliminará \"$name\" y perderás la organización de sus aplicaciones en la pantalla principal. Esta acción no se puede deshacer.';
  }

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Nada';

  @override
  String get dialogOptionBackButtonActionShowScreensaver =>
      'Mostrar salvapantallas';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Mostrar reloj';

  @override
  String get dialogTextNoFileExplorer =>
      'Por favor, instale un gestor de archivos para seleccionar una imagen.';

  @override
  String get dialogTitleBackButtonAction =>
      'Elegir la acción del botón \'Atrás\'';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Categoría)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Fecha con formato: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Hora con formato: $timeString';
  }

  @override
  String get gradient => 'Gradiente';

  @override
  String get grid => 'Cuadrícula';

  @override
  String get height => 'Altura';

  @override
  String get hide => 'Ocultar';

  @override
  String get hiddenApplications => 'Aplicaciones ocultas';

  @override
  String get launcherSections => 'Secciones';

  @override
  String get layout => 'Distribución';

  @override
  String get loading => 'Cargando';

  @override
  String get manual => 'Manual';

  @override
  String get modifySection => 'Modificar sección';

  @override
  String get mustNotBeEmpty => 'No debe estar vacío';

  @override
  String get name => 'Nombre';

  @override
  String get newSection => 'Nueva sección';

  @override
  String get noDateFormatSpecified => 'Sin formato de fecha';

  @override
  String get noTimeFormatSpecified => 'Sin formato de hora';

  @override
  String get nonTvApplications => 'Otras aplicaciones';

  @override
  String get open => 'Abrir';

  @override
  String get orSelectFormatSpecifiers =>
      'O seleccione especificadores de formato';

  @override
  String get picture => 'Imagen';

  @override
  String removeFrom(String name) {
    return 'Remover de $name';
  }

  @override
  String get renameCategory => 'Renombrar categoría';

  @override
  String get reorder => 'Reordenar';

  @override
  String get row => 'Fila';

  @override
  String get rowHeight => 'Row height';

  @override
  String get save => 'Guardar';

  @override
  String get spacer => 'Espaciador';

  @override
  String get spacerMaxHeightRequirement =>
      'Debe ser mayor a cero y menor o igual a 500';

  @override
  String get statusBar => 'Barra de estado';

  @override
  String get settings => 'Ajustes';

  @override
  String get show => 'Mostrar';

  @override
  String get showCategoryTitles => 'Mostrar títulos de categorías';

  @override
  String get sort => 'Orden';

  @override
  String get systemSettings => 'Ajustes del sistema';

  @override
  String textAboutDialog(String repoUrl) {
    return 'FLauncherPro es un fork personalizado de FLauncher, un lanzador de aplicaciones alternativo de código abierto para Android TV.\nCódigo fuente original disponible en $repoUrl.\n\nLogo original creado por Katie (@fureturoe) y diseño por @FXCostanzo.';
  }

  @override
  String get textEmptyCategory => 'Esta sección está vacía';

  @override
  String get textEmptyCategoryHint => 'Selecciona para agregar aplicaciones';

  @override
  String get time => 'Hora';

  @override
  String get titleStatusBarSettingsPage =>
      'Elija la información a mostrar en la barra de estado';

  @override
  String get tvApplications => 'Aplicaciones del televisor';

  @override
  String get type => 'Tipo';

  @override
  String get typeInTheDateFormat => 'Escriba el formato de fecha';

  @override
  String get typeInTheHourFormat => 'Escriba el formato de hora';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String get wallpaper => 'Fondo de pantalla';

  @override
  String get withEllipsisAddTo => 'Añadir a...';

  @override
  String get appearancePanelTitle => 'Apariencia';

  @override
  String get appearancePanelSubtitle => 'Temas, colores y estilo visual';

  @override
  String get wallpaperSettingsSubtitle =>
      'Elegir el fondo de pantalla del launcher';

  @override
  String get themeColorTitle => 'Tema de color';

  @override
  String get themeColorSubtitle =>
      'Color de resaltado y de las secciones por defecto';

  @override
  String get showCategoryTitlesSubtitle =>
      'Mostrar el nombre de cada sección en la pantalla principal';

  @override
  String get highlightColorDialogDescription =>
      'Define el color de resaltado y los colores por defecto de las secciones, para que se vean coordinados. Los cambios se aplican al instante.';

  @override
  String get livePreview => 'Vista previa en vivo';

  @override
  String get customColorLabel => 'Personalizado';

  @override
  String get hue => 'Tono';

  @override
  String get saturation => 'Saturación';

  @override
  String get brightness => 'Brillo';

  @override
  String get close => 'Cerrar';

  @override
  String get homeScreenPanelTitle => 'Pantalla de inicio';

  @override
  String get homeScreenPanelSubtitle =>
      'Tamaño de tarjetas, apps por fila y oscurecimiento';

  @override
  String get cardSizeTitle => 'Tamaño de tarjeta';

  @override
  String get cardSizeSubtitle =>
      'Alto de las tarjetas en las secciones de tipo fila';

  @override
  String get appsPerRowTitle => 'Aplicaciones por fila';

  @override
  String get appsPerRowSubtitle => 'Columnas en las secciones de tipo grilla';

  @override
  String get cardSizeSmall => 'Pequeño';

  @override
  String get cardSizeMedium => 'Mediano';

  @override
  String get cardSizeLarge => 'Grande';

  @override
  String get backgroundDarkeningTitle => 'Oscurecimiento del fondo';

  @override
  String get backgroundDarkeningSubtitle =>
      'Oscurece el fondo para que resalten más las tarjetas';

  @override
  String get remoteControlPanelTitle => 'Mando y navegación';

  @override
  String get remoteControlPanelSubtitle =>
      'Resaltado de foco, sonidos y botón \'Atrás\'';

  @override
  String get appHighlightAnimationSubtitle =>
      'Mostrar un borde blanco en la app enfocada (el resplandor de color se ve siempre)';

  @override
  String get appKeyClickSubtitle => 'Sonido al navegar entre apps';

  @override
  String get backButtonActionSubtitle =>
      'Qué hace el botón \'Atrás\' del mando en el inicio';

  @override
  String get launcherSectionsSubtitle =>
      'Crear y editar las secciones de la pantalla principal';

  @override
  String get applicationsSubtitle =>
      'Mostrar, ocultar y organizar las apps instaladas';

  @override
  String get statusBarSubtitle =>
      'Reloj, fecha y comportamiento de la barra superior';

  @override
  String get systemSettingsSubtitle => 'Abrir los ajustes de Android TV';

  @override
  String get aboutFlauncherSubtitle => 'Versión y licencia de la aplicación';

  @override
  String get personalizationSectionHeader => 'Personalización';

  @override
  String get systemSectionHeader => 'Sistema y preferencias';

  @override
  String get autoHideAppBarSubtitle =>
      'Ocultar la barra superior cuando no se usa';

  @override
  String get showDateSubtitle => 'Mostrar la fecha en la barra superior';

  @override
  String get showTimeSubtitle => 'Mostrar la hora en la barra superior';

  @override
  String get dateAndTimeFormatSubtitle =>
      'Formato de la fecha y la hora mostradas';

  @override
  String get generalInfoGroupLabel => 'INFORMACIÓN GENERAL';

  @override
  String get organizationGroupLabel => 'ORGANIZACIÓN Y DISTRIBUCIÓN';

  @override
  String get previewGroupLabel => 'VISTA PREVIA';

  @override
  String get continueWatching => 'Continuar viendo';

  @override
  String get gradientPanelTitle => 'Degradado';
}
