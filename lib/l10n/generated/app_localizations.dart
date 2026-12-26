import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @aboutFlauncher.
  ///
  /// In en, this message translates to:
  /// **'About FLauncherPro'**
  String get aboutFlauncher;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @addSection.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get addSection;

  /// No description provided for @alphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get alphabetical;

  /// No description provided for @appCardHighlightAnimation.
  ///
  /// In en, this message translates to:
  /// **'App card highlight animation'**
  String get appCardHighlightAnimation;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'Application info'**
  String get appInfo;

  /// No description provided for @appKeyClick.
  ///
  /// In en, this message translates to:
  /// **'Click sound on key press'**
  String get appKeyClick;

  /// No description provided for @applications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get applications;

  /// No description provided for @autoHideAppBar.
  ///
  /// In en, this message translates to:
  /// **'Automatically hide status bar'**
  String get autoHideAppBar;

  /// No description provided for @backButtonAction.
  ///
  /// In en, this message translates to:
  /// **'Back button action'**
  String get backButtonAction;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @columnCount.
  ///
  /// In en, this message translates to:
  /// **'Column count'**
  String get columnCount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dateAndTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Date and time format'**
  String get dateAndTimeFormat;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteSectionConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this section?'**
  String get deleteSectionConfirmTitle;

  /// No description provided for @deleteSectionConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted and you\'ll lose the organization of its apps on the home screen. This can\'t be undone.'**
  String deleteSectionConfirmMessage(String name);

  /// No description provided for @dialogOptionBackButtonActionDoNothing.
  ///
  /// In en, this message translates to:
  /// **'Do nothing'**
  String get dialogOptionBackButtonActionDoNothing;

  /// No description provided for @dialogOptionBackButtonActionShowScreensaver.
  ///
  /// In en, this message translates to:
  /// **'Show screensaver'**
  String get dialogOptionBackButtonActionShowScreensaver;

  /// No description provided for @dialogOptionBackButtonActionShowClock.
  ///
  /// In en, this message translates to:
  /// **'Show clock'**
  String get dialogOptionBackButtonActionShowClock;

  /// No description provided for @dialogTextNoFileExplorer.
  ///
  /// In en, this message translates to:
  /// **'Please install a file explorer in order to pick a picture.'**
  String get dialogTextNoFileExplorer;

  /// No description provided for @dialogTitleBackButtonAction.
  ///
  /// In en, this message translates to:
  /// **'Choose the back button action'**
  String get dialogTitleBackButtonAction;

  /// No description provided for @disambiguateCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (Category)'**
  String disambiguateCategoryTitle(String title);

  /// No description provided for @formattedDate.
  ///
  /// In en, this message translates to:
  /// **'Formatted date: {dateString}'**
  String formattedDate(String dateString);

  /// No description provided for @formattedTime.
  ///
  /// In en, this message translates to:
  /// **'Formatted time: {timeString}'**
  String formattedTime(String timeString);

  /// No description provided for @gradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get gradient;

  /// No description provided for @grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get grid;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @hiddenApplications.
  ///
  /// In en, this message translates to:
  /// **'Hidden applications'**
  String get hiddenApplications;

  /// No description provided for @launcherSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get launcherSections;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @modifySection.
  ///
  /// In en, this message translates to:
  /// **'Modify section'**
  String get modifySection;

  /// No description provided for @mustNotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Must not be empty'**
  String get mustNotBeEmpty;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @newSection.
  ///
  /// In en, this message translates to:
  /// **'New section'**
  String get newSection;

  /// No description provided for @noDateFormatSpecified.
  ///
  /// In en, this message translates to:
  /// **'No date format specified'**
  String get noDateFormatSpecified;

  /// No description provided for @noTimeFormatSpecified.
  ///
  /// In en, this message translates to:
  /// **'No time format specified'**
  String get noTimeFormatSpecified;

  /// No description provided for @nonTvApplications.
  ///
  /// In en, this message translates to:
  /// **'Non-TV applications'**
  String get nonTvApplications;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @orSelectFormatSpecifiers.
  ///
  /// In en, this message translates to:
  /// **'Or select format specifiers'**
  String get orSelectFormatSpecifiers;

  /// No description provided for @picture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get picture;

  /// No description provided for @removeFrom.
  ///
  /// In en, this message translates to:
  /// **'Remove from {name}'**
  String removeFrom(String name);

  /// No description provided for @renameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get renameCategory;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @row.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get row;

  /// No description provided for @rowHeight.
  ///
  /// In en, this message translates to:
  /// **'Row height'**
  String get rowHeight;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @spacer.
  ///
  /// In en, this message translates to:
  /// **'Spacer'**
  String get spacer;

  /// No description provided for @spacerMaxHeightRequirement.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than 0 and less than or equal to 500'**
  String get spacerMaxHeightRequirement;

  /// No description provided for @statusBar.
  ///
  /// In en, this message translates to:
  /// **'Status bar'**
  String get statusBar;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @showCategoryTitles.
  ///
  /// In en, this message translates to:
  /// **'Show category titles'**
  String get showCategoryTitles;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get systemSettings;

  /// No description provided for @textAboutDialog.
  ///
  /// In en, this message translates to:
  /// **'FLauncherPro is a custom fork of FLauncher, an open-source alternative launcher for Android TV.\nOriginal source code available at {repoUrl}.\n\nOriginal logo by Katie (@fureturoe), design by @FXCostanzo.'**
  String textAboutDialog(String repoUrl);

  /// No description provided for @textEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'This section is empty'**
  String get textEmptyCategory;

  /// No description provided for @textEmptyCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select to add applications'**
  String get textEmptyCategoryHint;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @titleStatusBarSettingsPage.
  ///
  /// In en, this message translates to:
  /// **'Choose what to display in the status bar'**
  String get titleStatusBarSettingsPage;

  /// No description provided for @tvApplications.
  ///
  /// In en, this message translates to:
  /// **'TV applications'**
  String get tvApplications;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @typeInTheDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Type in the date format'**
  String get typeInTheDateFormat;

  /// No description provided for @typeInTheHourFormat.
  ///
  /// In en, this message translates to:
  /// **'Type in the hour format'**
  String get typeInTheHourFormat;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @wallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get wallpaper;

  /// No description provided for @withEllipsisAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to...'**
  String get withEllipsisAddTo;

  /// No description provided for @appearancePanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearancePanelTitle;

  /// No description provided for @appearancePanelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Themes, colors and visual style'**
  String get appearancePanelSubtitle;

  /// No description provided for @wallpaperSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the launcher\'s wallpaper'**
  String get wallpaperSettingsSubtitle;

  /// No description provided for @themeColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Color theme'**
  String get themeColorTitle;

  /// No description provided for @themeColorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Highlight color and default section colors'**
  String get themeColorSubtitle;

  /// No description provided for @showCategoryTitlesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show each section\'s name on the home screen'**
  String get showCategoryTitlesSubtitle;

  /// No description provided for @highlightColorDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Sets the highlight color and the default section colors so they look coordinated. Changes apply instantly.'**
  String get highlightColorDialogDescription;

  /// No description provided for @livePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get livePreview;

  /// No description provided for @customColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customColorLabel;

  /// No description provided for @hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get hue;

  /// No description provided for @saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get saturation;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @homeScreenPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get homeScreenPanelTitle;

  /// No description provided for @homeScreenPanelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Card size, apps per row and darkening'**
  String get homeScreenPanelSubtitle;

  /// No description provided for @cardSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Card size'**
  String get cardSizeTitle;

  /// No description provided for @cardSizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Height of cards in row-type sections'**
  String get cardSizeSubtitle;

  /// No description provided for @appsPerRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps per row'**
  String get appsPerRowTitle;

  /// No description provided for @appsPerRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Columns in grid-type sections'**
  String get appsPerRowSubtitle;

  /// No description provided for @cardSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get cardSizeSmall;

  /// No description provided for @cardSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get cardSizeMedium;

  /// No description provided for @cardSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get cardSizeLarge;

  /// No description provided for @backgroundDarkeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Background darkening'**
  String get backgroundDarkeningTitle;

  /// No description provided for @backgroundDarkeningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Darkens the background so cards stand out more'**
  String get backgroundDarkeningSubtitle;

  /// No description provided for @remoteControlPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote and navigation'**
  String get remoteControlPanelTitle;

  /// No description provided for @remoteControlPanelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Focus highlight, sounds and \'Back\' button'**
  String get remoteControlPanelSubtitle;

  /// No description provided for @appHighlightAnimationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show a white border on the focused app (the color glow always shows)'**
  String get appHighlightAnimationSubtitle;

  /// No description provided for @appKeyClickSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sound when navigating between apps'**
  String get appKeyClickSubtitle;

  /// No description provided for @backButtonActionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the remote\'s \'Back\' button does on the home screen'**
  String get backButtonActionSubtitle;

  /// No description provided for @launcherSectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create and edit the home screen\'s sections'**
  String get launcherSectionsSubtitle;

  /// No description provided for @applicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show, hide and organize installed apps'**
  String get applicationsSubtitle;

  /// No description provided for @statusBarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clock, date and top bar behavior'**
  String get statusBarSubtitle;

  /// No description provided for @systemSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open Android TV settings'**
  String get systemSettingsSubtitle;

  /// No description provided for @aboutFlauncherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App version and license'**
  String get aboutFlauncherSubtitle;

  /// No description provided for @personalizationSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get personalizationSectionHeader;

  /// No description provided for @systemSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'System and preferences'**
  String get systemSectionHeader;

  /// No description provided for @autoHideAppBarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide the status bar when not in use'**
  String get autoHideAppBarSubtitle;

  /// No description provided for @showDateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the date in the status bar'**
  String get showDateSubtitle;

  /// No description provided for @showTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the time in the status bar'**
  String get showTimeSubtitle;

  /// No description provided for @dateAndTimeFormatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Format of the displayed date and time'**
  String get dateAndTimeFormatSubtitle;

  /// No description provided for @generalInfoGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'GENERAL INFORMATION'**
  String get generalInfoGroupLabel;

  /// No description provided for @organizationGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'ORGANIZATION AND LAYOUT'**
  String get organizationGroupLabel;

  /// No description provided for @previewGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'PREVIEW'**
  String get previewGroupLabel;

  /// No description provided for @continueWatching.
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get continueWatching;

  /// No description provided for @gradientPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get gradientPanelTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
