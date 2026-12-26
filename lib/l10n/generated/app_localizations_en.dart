// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutFlauncher => 'About FLauncherPro';

  @override
  String get addCategory => 'Add category';

  @override
  String get addSection => 'Add section';

  @override
  String get alphabetical => 'Alphabetical';

  @override
  String get appCardHighlightAnimation => 'App card highlight animation';

  @override
  String get appInfo => 'Application info';

  @override
  String get appKeyClick => 'Click sound on key press';

  @override
  String get applications => 'Applications';

  @override
  String get autoHideAppBar => 'Automatically hide status bar';

  @override
  String get backButtonAction => 'Back button action';

  @override
  String get category => 'Category';

  @override
  String get categories => 'Categories';

  @override
  String get color => 'Color';

  @override
  String get columnCount => 'Column count';

  @override
  String get date => 'Date';

  @override
  String get dateAndTimeFormat => 'Date and time format';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteSectionConfirmTitle => 'Delete this section?';

  @override
  String deleteSectionConfirmMessage(String name) {
    return '\"$name\" will be deleted and you\'ll lose the organization of its apps on the home screen. This can\'t be undone.';
  }

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Do nothing';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Show screensaver';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Show clock';

  @override
  String get dialogTextNoFileExplorer =>
      'Please install a file explorer in order to pick a picture.';

  @override
  String get dialogTitleBackButtonAction => 'Choose the back button action';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Category)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Formatted date: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Formatted time: $timeString';
  }

  @override
  String get gradient => 'Gradient';

  @override
  String get grid => 'Grid';

  @override
  String get height => 'Height';

  @override
  String get hide => 'Hide';

  @override
  String get hiddenApplications => 'Hidden applications';

  @override
  String get launcherSections => 'Sections';

  @override
  String get layout => 'Layout';

  @override
  String get loading => 'Loading';

  @override
  String get manual => 'Manual';

  @override
  String get modifySection => 'Modify section';

  @override
  String get mustNotBeEmpty => 'Must not be empty';

  @override
  String get name => 'Name';

  @override
  String get newSection => 'New section';

  @override
  String get noDateFormatSpecified => 'No date format specified';

  @override
  String get noTimeFormatSpecified => 'No time format specified';

  @override
  String get nonTvApplications => 'Non-TV applications';

  @override
  String get open => 'Open';

  @override
  String get orSelectFormatSpecifiers => 'Or select format specifiers';

  @override
  String get picture => 'Picture';

  @override
  String removeFrom(String name) {
    return 'Remove from $name';
  }

  @override
  String get renameCategory => 'Rename category';

  @override
  String get reorder => 'Reorder';

  @override
  String get row => 'Row';

  @override
  String get rowHeight => 'Row height';

  @override
  String get save => 'Save';

  @override
  String get spacer => 'Spacer';

  @override
  String get spacerMaxHeightRequirement =>
      'Must be greater than 0 and less than or equal to 500';

  @override
  String get statusBar => 'Status bar';

  @override
  String get settings => 'Settings';

  @override
  String get show => 'Show';

  @override
  String get showCategoryTitles => 'Show category titles';

  @override
  String get sort => 'Sort';

  @override
  String get systemSettings => 'System settings';

  @override
  String textAboutDialog(String repoUrl) {
    return 'FLauncherPro is a custom fork of FLauncher, an open-source alternative launcher for Android TV.\nOriginal source code available at $repoUrl.\n\nOriginal logo by Katie (@fureturoe), design by @FXCostanzo.';
  }

  @override
  String get textEmptyCategory => 'This section is empty';

  @override
  String get textEmptyCategoryHint => 'Select to add applications';

  @override
  String get time => 'Time';

  @override
  String get titleStatusBarSettingsPage =>
      'Choose what to display in the status bar';

  @override
  String get tvApplications => 'TV applications';

  @override
  String get type => 'Type';

  @override
  String get typeInTheDateFormat => 'Type in the date format';

  @override
  String get typeInTheHourFormat => 'Type in the hour format';

  @override
  String get uninstall => 'Uninstall';

  @override
  String get wallpaper => 'Wallpaper';

  @override
  String get withEllipsisAddTo => 'Add to...';

  @override
  String get appearancePanelTitle => 'Appearance';

  @override
  String get appearancePanelSubtitle => 'Themes, colors and visual style';

  @override
  String get wallpaperSettingsSubtitle => 'Choose the launcher\'s wallpaper';

  @override
  String get themeColorTitle => 'Color theme';

  @override
  String get themeColorSubtitle => 'Highlight color and default section colors';

  @override
  String get showCategoryTitlesSubtitle =>
      'Show each section\'s name on the home screen';

  @override
  String get highlightColorDialogDescription =>
      'Sets the highlight color and the default section colors so they look coordinated. Changes apply instantly.';

  @override
  String get livePreview => 'Live preview';

  @override
  String get customColorLabel => 'Custom';

  @override
  String get hue => 'Hue';

  @override
  String get saturation => 'Saturation';

  @override
  String get brightness => 'Brightness';

  @override
  String get close => 'Close';

  @override
  String get homeScreenPanelTitle => 'Home screen';

  @override
  String get homeScreenPanelSubtitle => 'Card size, apps per row and darkening';

  @override
  String get cardSizeTitle => 'Card size';

  @override
  String get cardSizeSubtitle => 'Height of cards in row-type sections';

  @override
  String get appsPerRowTitle => 'Apps per row';

  @override
  String get appsPerRowSubtitle => 'Columns in grid-type sections';

  @override
  String get cardSizeSmall => 'Small';

  @override
  String get cardSizeMedium => 'Medium';

  @override
  String get cardSizeLarge => 'Large';

  @override
  String get backgroundDarkeningTitle => 'Background darkening';

  @override
  String get backgroundDarkeningSubtitle =>
      'Darkens the background so cards stand out more';

  @override
  String get remoteControlPanelTitle => 'Remote and navigation';

  @override
  String get remoteControlPanelSubtitle =>
      'Focus highlight, sounds and \'Back\' button';

  @override
  String get appHighlightAnimationSubtitle =>
      'Show a white border on the focused app (the color glow always shows)';

  @override
  String get appKeyClickSubtitle => 'Sound when navigating between apps';

  @override
  String get backButtonActionSubtitle =>
      'What the remote\'s \'Back\' button does on the home screen';

  @override
  String get launcherSectionsSubtitle =>
      'Create and edit the home screen\'s sections';

  @override
  String get applicationsSubtitle => 'Show, hide and organize installed apps';

  @override
  String get statusBarSubtitle => 'Clock, date and top bar behavior';

  @override
  String get systemSettingsSubtitle => 'Open Android TV settings';

  @override
  String get aboutFlauncherSubtitle => 'App version and license';

  @override
  String get personalizationSectionHeader => 'Personalization';

  @override
  String get systemSectionHeader => 'System and preferences';

  @override
  String get autoHideAppBarSubtitle => 'Hide the status bar when not in use';

  @override
  String get showDateSubtitle => 'Show the date in the status bar';

  @override
  String get showTimeSubtitle => 'Show the time in the status bar';

  @override
  String get dateAndTimeFormatSubtitle =>
      'Format of the displayed date and time';

  @override
  String get generalInfoGroupLabel => 'GENERAL INFORMATION';

  @override
  String get organizationGroupLabel => 'ORGANIZATION AND LAYOUT';

  @override
  String get previewGroupLabel => 'PREVIEW';

  @override
  String get continueWatching => 'Continue watching';

  @override
  String get gradientPanelTitle => 'Gradient';
}
