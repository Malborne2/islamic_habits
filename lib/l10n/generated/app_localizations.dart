import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_ur.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fa'),
    Locale('fi'),
    Locale('id'),
    Locale('ja'),
    Locale('nb'),
    Locale('sv'),
    Locale('ur')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Islamic Habits'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get navPrayerTimes;

  /// No description provided for @navAllHabits.
  ///
  /// In en, this message translates to:
  /// **'All habits'**
  String get navAllHabits;

  /// No description provided for @navFivePrayers.
  ///
  /// In en, this message translates to:
  /// **'The five prayers'**
  String get navFivePrayers;

  /// No description provided for @navAddHabit.
  ///
  /// In en, this message translates to:
  /// **'Add new habit'**
  String get navAddHabit;

  /// No description provided for @editHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabitTitle;

  /// No description provided for @editHabitAction.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabitAction;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @navAzkar.
  ///
  /// In en, this message translates to:
  /// **'Azkar'**
  String get navAzkar;

  /// No description provided for @azkarReset.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get azkarReset;

  /// No description provided for @azkarMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning azkar'**
  String get azkarMorning;

  /// No description provided for @azkarEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening azkar'**
  String get azkarEvening;

  /// No description provided for @azkarAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After prayer'**
  String get azkarAfterPrayer;

  /// No description provided for @azkarSleep.
  ///
  /// In en, this message translates to:
  /// **'Before sleep'**
  String get azkarSleep;

  /// No description provided for @azkarWake.
  ///
  /// In en, this message translates to:
  /// **'On waking'**
  String get azkarWake;

  /// No description provided for @azkarAddHabit.
  ///
  /// In en, this message translates to:
  /// **'Add as a daily habit'**
  String get azkarAddHabit;

  /// No description provided for @azkarHabitAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to your habits'**
  String get azkarHabitAdded;

  /// No description provided for @reminderAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After {prayer}'**
  String reminderAfterPrayer(String prayer);

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsStartOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Start of week'**
  String get settingsStartOfWeek;

  /// No description provided for @settingsWidgetTransparency.
  ///
  /// In en, this message translates to:
  /// **'Home screen widget transparency'**
  String get settingsWidgetTransparency;

  /// No description provided for @settingsPrayerTimeSettings.
  ///
  /// In en, this message translates to:
  /// **'Prayer time settings'**
  String get settingsPrayerTimeSettings;

  /// No description provided for @settingsPrayerTimeSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Location, calculation method, and prayer reminders'**
  String get settingsPrayerTimeSettingsSubtitle;

  /// No description provided for @settingsBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsBackupRestore;

  /// No description provided for @settingsBackupRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export or restore your habit data'**
  String get settingsBackupRestoreSubtitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get settingsLanguageSystem;

  /// No description provided for @todayHabits.
  ///
  /// In en, this message translates to:
  /// **'Today\'s habits'**
  String get todayHabits;

  /// No description provided for @todayProgress.
  ///
  /// In en, this message translates to:
  /// **'Today: {completed} / {total} habits done'**
  String todayProgress(int completed, int total);

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {daysText} · {habitName}'**
  String longestStreak(String daysText, String habitName);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your prayer settings have unsaved changes. Do you want to save them before leaving?'**
  String get unsavedChangesMessage;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChanges;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get unarchive;

  /// No description provided for @archivedHabits.
  ///
  /// In en, this message translates to:
  /// **'Archived habits'**
  String get archivedHabits;

  /// No description provided for @noArchivedHabits.
  ///
  /// In en, this message translates to:
  /// **'No archived habits'**
  String get noArchivedHabits;

  /// No description provided for @archivedHabitsHint.
  ///
  /// In en, this message translates to:
  /// **'Archived habits keep their history but are hidden from Home and statistics.'**
  String get archivedHabitsHint;

  /// No description provided for @habitIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get habitIcon;

  /// No description provided for @chooseIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose icon'**
  String get chooseIcon;

  /// No description provided for @removeIcon.
  ///
  /// In en, this message translates to:
  /// **'Remove icon'**
  String get removeIcon;

  /// No description provided for @deleteHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete habit?'**
  String get deleteHabitTitle;

  /// No description provided for @deleteHabitMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and all of its history will be permanently deleted. This cannot be undone.'**
  String deleteHabitMessage(String name);

  /// No description provided for @habitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Habit deleted'**
  String get habitDeleted;

  /// No description provided for @habitArchived.
  ///
  /// In en, this message translates to:
  /// **'Habit archived'**
  String get habitArchived;

  /// No description provided for @habitRestored.
  ///
  /// In en, this message translates to:
  /// **'Habit restored'**
  String get habitRestored;

  /// No description provided for @setValue.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setValue;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @restoreFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreFromBackup;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitName;

  /// No description provided for @successMetric.
  ///
  /// In en, this message translates to:
  /// **'Success metric'**
  String get successMetric;

  /// No description provided for @yesNo.
  ///
  /// In en, this message translates to:
  /// **'Yes / No'**
  String get yesNo;

  /// No description provided for @number.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get number;

  /// No description provided for @streakTarget.
  ///
  /// In en, this message translates to:
  /// **'Streak target'**
  String get streakTarget;

  /// No description provided for @targetStreakDays.
  ///
  /// In en, this message translates to:
  /// **'Target streak (days)'**
  String get targetStreakDays;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @certainDaysOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Certain days of the week'**
  String get certainDaysOfWeek;

  /// No description provided for @timesPerWeek.
  ///
  /// In en, this message translates to:
  /// **'A number of times per week'**
  String get timesPerWeek;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @saveHabit.
  ///
  /// In en, this message translates to:
  /// **'Save habit'**
  String get saveHabit;

  /// No description provided for @habitFajrPrayer.
  ///
  /// In en, this message translates to:
  /// **'Al Fajir Prayer'**
  String get habitFajrPrayer;

  /// No description provided for @habitDhuhrPrayer.
  ///
  /// In en, this message translates to:
  /// **'Al Dhuhr Prayer'**
  String get habitDhuhrPrayer;

  /// No description provided for @habitAsrPrayer.
  ///
  /// In en, this message translates to:
  /// **'Al Asr Prayer'**
  String get habitAsrPrayer;

  /// No description provided for @habitMaghribPrayer.
  ///
  /// In en, this message translates to:
  /// **'Al Magrib Prayer'**
  String get habitMaghribPrayer;

  /// No description provided for @habitIshaPrayer.
  ///
  /// In en, this message translates to:
  /// **'Al Isha Prayer'**
  String get habitIshaPrayer;

  /// No description provided for @habitRecitingQuran.
  ///
  /// In en, this message translates to:
  /// **'Reciting the Quran'**
  String get habitRecitingQuran;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Al Fajir'**
  String get prayerFajr;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Al Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Al Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Al Magrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Al Isha'**
  String get prayerIsha;

  /// No description provided for @notifyMode.
  ///
  /// In en, this message translates to:
  /// **'Notify'**
  String get notifyMode;

  /// No description provided for @silentMode.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get silentMode;

  /// No description provided for @adhanMode.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get adhanMode;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @settingsNumerals.
  ///
  /// In en, this message translates to:
  /// **'Numerals'**
  String get settingsNumerals;

  /// No description provided for @numeralsWestern.
  ///
  /// In en, this message translates to:
  /// **'Western (0, 1, 2…)'**
  String get numeralsWestern;

  /// No description provided for @numeralsEastern.
  ///
  /// In en, this message translates to:
  /// **'Eastern Arabic-Indic (٠, ١, ٢…)'**
  String get numeralsEastern;

  /// No description provided for @unitPages.
  ///
  /// In en, this message translates to:
  /// **'pages'**
  String get unitPages;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete this entry?'**
  String get deleteEntryConfirm;

  /// No description provided for @targetAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get targetAmountLabel;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @timesPerWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Times per week'**
  String get timesPerWeekLabel;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreBackupTitle;

  /// No description provided for @restoreBackupConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will replace all habits currently stored on this device with the ones from the selected backup. Continue?'**
  String get restoreBackupConfirm;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was not granted'**
  String get notificationPermissionDenied;

  /// No description provided for @prayerRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shortly after each iqama, ask whether you prayed'**
  String get prayerRemindersSubtitle;

  /// No description provided for @reminderAfterIqama.
  ///
  /// In en, this message translates to:
  /// **'Ask after iqama'**
  String get reminderAfterIqama;

  /// No description provided for @azkarCountOnBeads.
  ///
  /// In en, this message translates to:
  /// **'Count on beads'**
  String get azkarCountOnBeads;

  /// No description provided for @azkarAllAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'All after-prayer azkar'**
  String get azkarAllAfterPrayer;

  /// No description provided for @reminderMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String reminderMinutesShort(int count);

  /// No description provided for @sendTestReminder.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder now'**
  String get sendTestReminder;

  /// No description provided for @batteryOptimizationHint.
  ///
  /// In en, this message translates to:
  /// **'If reminders still don\'t arrive at the right time, your phone\'s battery optimization may be delaying or blocking them in the background.'**
  String get batteryOptimizationHint;

  /// No description provided for @batteryOptimizationButton.
  ///
  /// In en, this message translates to:
  /// **'Exempt this app from battery optimization'**
  String get batteryOptimizationButton;

  /// No description provided for @exactAlarmButton.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarm times (recommended)'**
  String get exactAlarmButton;

  /// No description provided for @exactAlarmGranted.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are allowed — reminders will fire on time.'**
  String get exactAlarmGranted;

  /// No description provided for @exactAlarmNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are still not allowed — try the system settings screen that just opened.'**
  String get exactAlarmNotGranted;

  /// No description provided for @adhanTakbeerOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Takbeer only'**
  String get adhanTakbeerOnlyLabel;

  /// No description provided for @adhanTakbeerOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Stop after the opening takbeer instead of playing the full recording'**
  String get adhanTakbeerOnlyHint;

  /// No description provided for @adhanVoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Adhan voice'**
  String get adhanVoiceLabel;

  /// No description provided for @adhanVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Used for prayers set to the speaker (adhan) icon on the Prayer times screen.'**
  String get adhanVoiceHint;

  /// No description provided for @takbeerOnly.
  ///
  /// In en, this message translates to:
  /// **'Takbeer only'**
  String get takbeerOnly;

  /// No description provided for @fullAdhan.
  ///
  /// In en, this message translates to:
  /// **'Full Adhan'**
  String get fullAdhan;

  /// No description provided for @testAdhanVoice.
  ///
  /// In en, this message translates to:
  /// **'Test this voice'**
  String get testAdhanVoice;

  /// No description provided for @adhanAudioMissing.
  ///
  /// In en, this message translates to:
  /// **'No audio file bundled for this voice yet — add it under android/app/src/main/res/raw to hear it.'**
  String get adhanAudioMissing;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @latitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitudeLabel;

  /// No description provided for @longitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitudeLabel;

  /// No description provided for @citySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get citySearchHint;

  /// No description provided for @cityNotFoundPrompt.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find your city?'**
  String get cityNotFoundPrompt;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get pickOnMap;

  /// No description provided for @noCitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No cities found'**
  String get noCitiesFound;

  /// No description provided for @mapPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a location'**
  String get mapPickerTitle;

  /// No description provided for @mapPickerInstructions.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the map to set your prayer-time location'**
  String get mapPickerInstructions;

  /// No description provided for @useThisLocation.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get useThisLocation;

  /// No description provided for @customLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom location'**
  String get customLocationLabel;

  /// No description provided for @calculationMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calculationMethodLabel;

  /// No description provided for @madhabLabel.
  ///
  /// In en, this message translates to:
  /// **'Madhab (Asr calculation)'**
  String get madhabLabel;

  /// No description provided for @shafiLabel.
  ///
  /// In en, this message translates to:
  /// **'Shafi'**
  String get shafiLabel;

  /// No description provided for @hanafiLabel.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get hanafiLabel;

  /// No description provided for @manualCorrectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual correction (minutes)'**
  String get manualCorrectionLabel;

  /// No description provided for @adjFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get adjFajr;

  /// No description provided for @adjDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get adjDhuhr;

  /// No description provided for @adjAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get adjAsr;

  /// No description provided for @adjMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get adjMaghrib;

  /// No description provided for @adjIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get adjIsha;

  /// No description provided for @cityDoha.
  ///
  /// In en, this message translates to:
  /// **'Doha'**
  String get cityDoha;

  /// No description provided for @cityMecca.
  ///
  /// In en, this message translates to:
  /// **'Mecca'**
  String get cityMecca;

  /// No description provided for @cityMedina.
  ///
  /// In en, this message translates to:
  /// **'Medina'**
  String get cityMedina;

  /// No description provided for @cityCairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get cityCairo;

  /// No description provided for @cityIstanbul.
  ///
  /// In en, this message translates to:
  /// **'Istanbul'**
  String get cityIstanbul;

  /// No description provided for @cityJakarta.
  ///
  /// In en, this message translates to:
  /// **'Jakarta'**
  String get cityJakarta;

  /// No description provided for @cityKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get cityKarachi;

  /// No description provided for @cityLondon.
  ///
  /// In en, this message translates to:
  /// **'London'**
  String get cityLondon;

  /// No description provided for @cityNewYork.
  ///
  /// In en, this message translates to:
  /// **'New York'**
  String get cityNewYork;

  /// No description provided for @cityCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get cityCustom;

  /// No description provided for @notificationPrayerTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer time'**
  String get notificationPrayerTimeTitle;

  /// No description provided for @notificationPrayerTimeBody.
  ///
  /// In en, this message translates to:
  /// **'It is time for {prayerName}'**
  String notificationPrayerTimeBody(String prayerName);

  /// No description provided for @notificationReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminder'**
  String get notificationReminderTitle;

  /// No description provided for @notificationReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Did you pray {prayerName}?'**
  String notificationReminderBody(String prayerName);

  /// No description provided for @notificationYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get notificationYes;

  /// No description provided for @notificationNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get notificationNo;

  /// No description provided for @weekdayMonShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMonShort;

  /// No description provided for @weekdayTueShort.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTueShort;

  /// No description provided for @weekdayWedShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWedShort;

  /// No description provided for @weekdayThuShort.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThuShort;

  /// No description provided for @weekdayFriShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFriShort;

  /// No description provided for @weekdaySatShort.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySatShort;

  /// No description provided for @weekdaySunShort.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySunShort;

  /// No description provided for @pickAtLeastOneDay.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day of the week'**
  String get pickAtLeastOneDay;

  /// No description provided for @setValueTitle.
  ///
  /// In en, this message translates to:
  /// **'Set value'**
  String get setValueTitle;

  /// No description provided for @setUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'Set {unit}'**
  String setUnitTitle(String unit);

  /// No description provided for @metricCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current Streak'**
  String get metricCurrentStreak;

  /// No description provided for @metricStreakTarget.
  ///
  /// In en, this message translates to:
  /// **'Streak Target'**
  String get metricStreakTarget;

  /// No description provided for @metricMaximumStreak.
  ///
  /// In en, this message translates to:
  /// **'Maximum Streak'**
  String get metricMaximumStreak;

  /// No description provided for @metricSuccessPercentage.
  ///
  /// In en, this message translates to:
  /// **'Success Percentage'**
  String get metricSuccessPercentage;

  /// No description provided for @metricWeeklyAverage.
  ///
  /// In en, this message translates to:
  /// **'Weekly Average'**
  String get metricWeeklyAverage;

  /// No description provided for @metricMonthlyAverage.
  ///
  /// In en, this message translates to:
  /// **'Monthly Average'**
  String get metricMonthlyAverage;

  /// No description provided for @backupDescription.
  ///
  /// In en, this message translates to:
  /// **'All habit data is stored locally on this device. Export a backup file to keep a copy or move it to another device, for example by sharing it to a cloud drive or email.'**
  String get backupDescription;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(String error);

  /// No description provided for @restoredCount.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} habit(s)'**
  String restoredCount(int count);

  /// No description provided for @shareBackupText.
  ///
  /// In en, this message translates to:
  /// **'Islamic Habits backup'**
  String get shareBackupText;

  /// No description provided for @valueAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'New value added successfully'**
  String get valueAddedSuccess;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @methodMuslimWorldLeague.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMuslimWorldLeague;

  /// No description provided for @methodEgyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian'**
  String get methodEgyptian;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get methodKarachi;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura'**
  String get methodUmmAlQura;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get methodDubai;

  /// No description provided for @methodMoonSightingCommittee.
  ///
  /// In en, this message translates to:
  /// **'Moon Sighting Committee'**
  String get methodMoonSightingCommittee;

  /// No description provided for @methodNorthAmerica.
  ///
  /// In en, this message translates to:
  /// **'North America'**
  String get methodNorthAmerica;

  /// No description provided for @methodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get methodKuwait;

  /// No description provided for @methodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get methodQatar;

  /// No description provided for @methodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get methodSingapore;

  /// No description provided for @methodTurkey.
  ///
  /// In en, this message translates to:
  /// **'Turkey'**
  String get methodTurkey;

  /// No description provided for @methodTehran.
  ///
  /// In en, this message translates to:
  /// **'Tehran'**
  String get methodTehran;

  /// No description provided for @methodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get methodOther;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @nextPrayerCountdownHm.
  ///
  /// In en, this message translates to:
  /// **'in {hours}h {minutes}m'**
  String nextPrayerCountdownHm(int hours, int minutes);

  /// No description provided for @nextPrayerCountdownM.
  ///
  /// In en, this message translates to:
  /// **'in {minutes}m'**
  String nextPrayerCountdownM(int minutes);

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get customColor;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectColor;

  /// No description provided for @navStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStatistics;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit reminder'**
  String get reminderEnabledLabel;

  /// No description provided for @reminderEnabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get a notification on this habit\'s scheduled days at the time you choose'**
  String get reminderEnabledSubtitle;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTimeLabel;

  /// No description provided for @reminderIndependentHint.
  ///
  /// In en, this message translates to:
  /// **'This reminder is separate from prayer reminders and works even when prayer reminders are off.'**
  String get reminderIndependentHint;

  /// No description provided for @reminderDailyAt.
  ///
  /// In en, this message translates to:
  /// **'At {time}'**
  String reminderDailyAt(String time);

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @notificationHabitReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit reminder'**
  String get notificationHabitReminderTitle;

  /// No description provided for @notificationHabitReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Time for {habitName}'**
  String notificationHabitReminderBody(String habitName);

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterName;

  /// No description provided for @enterNumberGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than 0'**
  String get enterNumberGreaterThanZero;

  /// No description provided for @enterNumberOneToSeven.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to 7'**
  String get enterNumberOneToSeven;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Islamic Habits'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Build a consistent routine around prayer, Quran, and the habits that matter to you.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'One tap a day'**
  String get onboardingHabitsTitle;

  /// No description provided for @onboardingHabitsBody.
  ///
  /// In en, this message translates to:
  /// **'Track Yes/No and number habits, choose your own colors, and see your progress at a glance.'**
  String get onboardingHabitsBody;

  /// No description provided for @onboardingPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times, wherever you are'**
  String get onboardingPrayerTitle;

  /// No description provided for @onboardingPrayerBody.
  ///
  /// In en, this message translates to:
  /// **'Choose from thousands of cities or pick your exact location for accurate prayer times.'**
  String get onboardingPrayerBody;

  /// No description provided for @onboardingRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders that fit your day'**
  String get onboardingRemindersTitle;

  /// No description provided for @onboardingRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder for any habit and answer Yes or No right from the notification.'**
  String get onboardingRemindersBody;

  /// No description provided for @onboardingStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'See your progress'**
  String get onboardingStatsTitle;

  /// No description provided for @onboardingStatsBody.
  ///
  /// In en, this message translates to:
  /// **'Charts, streaks, and success rates help you stay motivated and spot what needs attention.'**
  String get onboardingStatsBody;

  /// No description provided for @onboardingTasbeehTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh Counter'**
  String get onboardingTasbeehTitle;

  /// No description provided for @onboardingTasbeehBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe the pearl to count your dhikr, choose a preset, and personalize your bead with colors and patterns.'**
  String get onboardingTasbeehBody;

  /// No description provided for @statisticsOverallSuccess.
  ///
  /// In en, this message translates to:
  /// **'Overall success'**
  String get statisticsOverallSuccess;

  /// No description provided for @statisticsOverallSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Across all tracked habit days'**
  String get statisticsOverallSuccessSubtitle;

  /// No description provided for @statisticsBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statisticsBestStreak;

  /// No description provided for @statisticsTotalHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get statisticsTotalHabits;

  /// No description provided for @statisticsDailyCompletion.
  ///
  /// In en, this message translates to:
  /// **'Daily completion'**
  String get statisticsDailyCompletion;

  /// No description provided for @statisticsDailyCompletionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your habit completion for the last 30 days'**
  String get statisticsDailyCompletionSubtitle;

  /// No description provided for @statisticsWeeklyProgress.
  ///
  /// In en, this message translates to:
  /// **'Weekly progress'**
  String get statisticsWeeklyProgress;

  /// No description provided for @statisticsWeeklyProgressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Average completion over the last four weeks'**
  String get statisticsWeeklyProgressSubtitle;

  /// No description provided for @statisticsMonthlyProgress.
  ///
  /// In en, this message translates to:
  /// **'Monthly progress'**
  String get statisticsMonthlyProgress;

  /// No description provided for @statisticsMonthlyProgressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Average completion over the last six months'**
  String get statisticsMonthlyProgressSubtitle;

  /// No description provided for @statisticsBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Habit breakdown'**
  String get statisticsBreakdown;

  /// No description provided for @statisticsBreakdownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Completed, missed, and unlogged habit days in the last 30 days'**
  String get statisticsBreakdownSubtitle;

  /// No description provided for @statisticsSuccess.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statisticsSuccess;

  /// No description provided for @statisticsMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statisticsMissed;

  /// No description provided for @statisticsNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get statisticsNoData;

  /// No description provided for @statisticsHabitPerformance.
  ///
  /// In en, this message translates to:
  /// **'Habit performance'**
  String get statisticsHabitPerformance;

  /// No description provided for @statisticsNoDataTitle.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get statisticsNoDataTitle;

  /// No description provided for @statisticsNoDataBody.
  ///
  /// In en, this message translates to:
  /// **'Start logging your habits to see charts, streaks, and success rates here.'**
  String get statisticsNoDataBody;

  /// No description provided for @navTasbeeh.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh'**
  String get navTasbeeh;

  /// No description provided for @tasbeehHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe any direction — the next bead rises out of the dark'**
  String get tasbeehHint;

  /// No description provided for @tasbeehReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get tasbeehReset;

  /// No description provided for @tasbeehGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached — may it be accepted'**
  String get tasbeehGoalReached;

  /// No description provided for @tasbeehKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get tasbeehKeepGoing;

  /// No description provided for @tasbeehMix.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get tasbeehMix;

  /// No description provided for @tasbeehChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your tasbeeh'**
  String get tasbeehChooseTitle;

  /// No description provided for @tasbeehPresetAfterPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'After-Prayer Tasbeeh'**
  String get tasbeehPresetAfterPrayerTitle;

  /// No description provided for @tasbeehPresetGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'General Tasbeeh'**
  String get tasbeehPresetGeneralTitle;

  /// No description provided for @tasbeehPresetSalawatTitle.
  ///
  /// In en, this message translates to:
  /// **'Salawat ۖ'**
  String get tasbeehPresetSalawatTitle;

  /// No description provided for @tasbeehPresetBaqiyatTitle.
  ///
  /// In en, this message translates to:
  /// **'Al-Baqiyat As-Salihat'**
  String get tasbeehPresetBaqiyatTitle;

  /// No description provided for @tasbeehPresetIstighfarTitle.
  ///
  /// In en, this message translates to:
  /// **'Istighfar'**
  String get tasbeehPresetIstighfarTitle;

  /// No description provided for @tasbeehPresetDuaYunusTitle.
  ///
  /// In en, this message translates to:
  /// **'Dua of Yunus ۖ'**
  String get tasbeehPresetDuaYunusTitle;

  /// No description provided for @tasbeehPresetKalimatanTitle.
  ///
  /// In en, this message translates to:
  /// **'Kalimatan (Two Words)'**
  String get tasbeehPresetKalimatanTitle;

  /// No description provided for @tasbeehColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get tasbeehColors;

  /// No description provided for @tasbeehPatterns.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get tasbeehPatterns;

  /// No description provided for @tasbeehUnlockAtStreak.
  ///
  /// In en, this message translates to:
  /// **'Unlock with a {days}-day streak'**
  String tasbeehUnlockAtStreak(int days);

  /// No description provided for @tasbeehLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Locked items unlock with your longest habit streak so far.'**
  String get tasbeehLockedHint;

  /// No description provided for @tasbeehDaysShort.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String tasbeehDaysShort(int days);

  /// No description provided for @reorderHabitsAction.
  ///
  /// In en, this message translates to:
  /// **'Reorder habits'**
  String get reorderHabitsAction;

  /// No description provided for @reorderHabitsHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a habit by its handle, or use the arrows, to change its order.'**
  String get reorderHabitsHint;

  /// No description provided for @reorderDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reorderDoneAction;

  /// No description provided for @moveHabitUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveHabitUp;

  /// No description provided for @moveHabitDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveHabitDown;

  /// No description provided for @autoPrayerSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Automatic settings'**
  String get autoPrayerSettingsLabel;

  /// No description provided for @autoPrayerSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Chosen for your city\'s country. Turn off to set them yourself.'**
  String get autoPrayerSettingsHint;

  /// No description provided for @iqamaLabel.
  ///
  /// In en, this message translates to:
  /// **'Iqama'**
  String get iqamaLabel;

  /// No description provided for @iqamaInLabel.
  ///
  /// In en, this message translates to:
  /// **'Iqama in'**
  String get iqamaInLabel;

  /// No description provided for @nextPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get nextPrayerLabel;

  /// No description provided for @channelPrayerReminders.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminders'**
  String get channelPrayerReminders;

  /// No description provided for @channelPrayerRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Asks whether you prayed, so you can log it'**
  String get channelPrayerRemindersDescription;

  /// No description provided for @channelAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get channelAdhan;

  /// No description provided for @channelAdhanDescription.
  ///
  /// In en, this message translates to:
  /// **'Plays the adhan at prayer time'**
  String get channelAdhanDescription;

  /// No description provided for @channelHabitReminders.
  ///
  /// In en, this message translates to:
  /// **'Habit reminders'**
  String get channelHabitReminders;

  /// No description provided for @channelHabitRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for your habits'**
  String get channelHabitRemindersDescription;

  /// No description provided for @notificationsOffHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off, so nothing will arrive.'**
  String get notificationsOffHint;

  /// No description provided for @turnOnNotifications.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOnNotifications;

  /// No description provided for @habitFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get habitFasting;

  /// No description provided for @fastingDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Days of fasting'**
  String get fastingDaysTitle;

  /// No description provided for @fastMonThu.
  ///
  /// In en, this message translates to:
  /// **'Monday and Thursday'**
  String get fastMonThu;

  /// No description provided for @fastWhiteDays.
  ///
  /// In en, this message translates to:
  /// **'White days (13, 14, 15)'**
  String get fastWhiteDays;

  /// No description provided for @fastTasuaAshura.
  ///
  /// In en, this message translates to:
  /// **'Tasu\'a and Ashura'**
  String get fastTasuaAshura;

  /// No description provided for @fastArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get fastArafah;

  /// No description provided for @fastWhiteDay.
  ///
  /// In en, this message translates to:
  /// **'White day'**
  String get fastWhiteDay;

  /// No description provided for @fastTasua.
  ///
  /// In en, this message translates to:
  /// **'Tasu\'a'**
  String get fastTasua;

  /// No description provided for @fastAshura.
  ///
  /// In en, this message translates to:
  /// **'Ashura'**
  String get fastAshura;

  /// No description provided for @notificationFastingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting tomorrow'**
  String get notificationFastingTitle;

  /// No description provided for @notificationFastingBody.
  ///
  /// In en, this message translates to:
  /// **'{reason}. Suhoor ends at {time}.'**
  String notificationFastingBody(String reason, String time);

  /// No description provided for @settingsHijriAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment'**
  String get settingsHijriAdjustment;

  /// No description provided for @navRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get navRamadan;

  /// No description provided for @ramadanDaysUntil.
  ///
  /// In en, this message translates to:
  /// **'Days until Ramadan'**
  String get ramadanDaysUntil;

  /// No description provided for @ramadanDay.
  ///
  /// In en, this message translates to:
  /// **'Day of Ramadan'**
  String get ramadanDay;

  /// No description provided for @habitTaraweeh.
  ///
  /// In en, this message translates to:
  /// **'Taraweeh'**
  String get habitTaraweeh;

  /// No description provided for @ramadanTaraweehHint.
  ///
  /// In en, this message translates to:
  /// **'Every night of Ramadan'**
  String get ramadanTaraweehHint;

  /// No description provided for @ramadanKhatma.
  ///
  /// In en, this message translates to:
  /// **'Quran khatma'**
  String get ramadanKhatma;

  /// No description provided for @ramadanKhatmaHint.
  ///
  /// In en, this message translates to:
  /// **'Raises your Quran habit\'s goal during Ramadan'**
  String get ramadanKhatmaHint;

  /// No description provided for @ramadanDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal in Ramadan'**
  String get ramadanDailyGoal;

  /// No description provided for @ramadanPagesPerDay.
  ///
  /// In en, this message translates to:
  /// **'{pages} pages a day'**
  String ramadanPagesPerDay(int pages);

  /// No description provided for @ramadanPagesRead.
  ///
  /// In en, this message translates to:
  /// **'{read} of {total} pages read'**
  String ramadanPagesRead(int read, int total);

  /// No description provided for @ramadanPagesToFinish.
  ///
  /// In en, this message translates to:
  /// **'{pages} pages a day to finish'**
  String ramadanPagesToFinish(int pages);

  /// No description provided for @ramadanPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Everything here ends at Eid.'**
  String get ramadanPlanHint;

  /// No description provided for @ramadanReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders before Ramadan'**
  String get ramadanReminders;

  /// No description provided for @ramadanRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'A week before and the evening before'**
  String get ramadanRemindersHint;

  /// No description provided for @notificationRamadanWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan is a week away'**
  String get notificationRamadanWeekTitle;

  /// No description provided for @notificationRamadanWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Open to set up your plan.'**
  String get notificationRamadanWeekBody;

  /// No description provided for @notificationRamadanEveTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan is expected tomorrow'**
  String get notificationRamadanEveTitle;

  /// No description provided for @notificationRamadanEveBody.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends at {time}.'**
  String notificationRamadanEveBody(String time);

  /// No description provided for @iqamaAfterAdhanTab.
  ///
  /// In en, this message translates to:
  /// **'Iqama after adhan'**
  String get iqamaAfterAdhanTab;

  /// No description provided for @iqamaSoundOption.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get iqamaSoundOption;

  /// No description provided for @iqamaVibrateOption.
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get iqamaVibrateOption;

  /// No description provided for @iqamaSilentOption.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get iqamaSilentOption;

  /// No description provided for @iqamaTimesLabel.
  ///
  /// In en, this message translates to:
  /// **'Iqama times'**
  String get iqamaTimesLabel;

  /// No description provided for @askPrayedLabel.
  ///
  /// In en, this message translates to:
  /// **'Ask if you prayed'**
  String get askPrayedLabel;

  /// No description provided for @minutesAfterIqama.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min after iqama'**
  String minutesAfterIqama(String minutes);

  /// No description provided for @differentPerPrayer.
  ///
  /// In en, this message translates to:
  /// **'Different for each prayer'**
  String get differentPerPrayer;

  /// No description provided for @iqamaAlertLabel.
  ///
  /// In en, this message translates to:
  /// **'Before iqama'**
  String get iqamaAlertLabel;

  /// No description provided for @notificationIqamaTitle.
  ///
  /// In en, this message translates to:
  /// **'Iqama soon'**
  String get notificationIqamaTitle;

  /// No description provided for @notificationIqamaBody.
  ///
  /// In en, this message translates to:
  /// **'{prayer} iqama in {minutes} minutes'**
  String notificationIqamaBody(String prayer, int minutes);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'en',
        'fa',
        'fi',
        'id',
        'ja',
        'nb',
        'sv',
        'ur'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'fi':
      return AppLocalizationsFi();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'nb':
      return AppLocalizationsNb();
    case 'sv':
      return AppLocalizationsSv();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
