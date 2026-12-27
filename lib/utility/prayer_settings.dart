import 'package:adhan/adhan.dart';
import 'package:islamic_habits/utility/auto_prayer_settings.dart';
import 'package:islamic_habits/utility/day_times.dart';
import 'package:islamic_habits/utility/local_timetables.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Per-prayer notification behavior, selected via the bell icon on the
// prayer times screen.
enum PrayerNotifyMode { notify, silent, adhan }

// Which reciter plays for prayers set to PrayerNotifyMode.adhan. `id` is the
// persisted preference value and part of the notification-channel name;
// `fullResource`/`takbeerResource` are filenames (without extension)
// expected at android/app/src/main/res/raw/. The "Takbeer only" vs "full
// recording" choice is a separate, orthogonal setting (PrayerSettings.
// adhanTakbeerOnly) — each voice ships both a full file and a pre-trimmed
// takbeer-only cut of the same recording, since Android's notification
// sound API can't stop partway through a file on its own. Add a voice by
// adding an entry here plus both audio files.
class AdhanVoiceOption {
  final String id;
  final String fullResource;
  final String takbeerResource;
  final String displayName;
  const AdhanVoiceOption(
      this.id, this.fullResource, this.takbeerResource, this.displayName);

  // Same two files as fullResource/takbeerResource, bundled a second time as
  // Flutter assets (see assets/adhan/ and pubspec.yaml) so the Settings
  // "Test this voice" preview can play them directly through an in-app
  // audio player instead of triggering a system notification.
  String get fullAsset => 'assets/adhan/$fullResource.mp3';
  String get takbeerAsset => 'assets/adhan/$takbeerResource.mp3';
}

const List<AdhanVoiceOption> kAdhanVoices = [
  AdhanVoiceOption(
      'voice1', 'adhan_01_full', 'adhan_01_takbeer', 'Ahmad Al-Haddad'),
  AdhanVoiceOption(
      'voice2', 'adhan_02_full', 'adhan_02_takbeer', 'Tariq Fathi Ahmad'),
  AdhanVoiceOption(
      'voice3', 'adhan_03_full', 'adhan_03_takbeer', 'Hamza Al-Majali'),
  AdhanVoiceOption(
      'voice4', 'adhan_04_full', 'adhan_04_takbeer', 'Ahmad Al-Kurdi'),
  AdhanVoiceOption('voice5', 'adhan_05_full', 'adhan_05_takbeer',
      'Rabah Bendareh Al-Jazairi'),
  AdhanVoiceOption(
      'voice6', 'adhan_06_full', 'adhan_06_takbeer', 'Al-Haram Al-Madani'),
  AdhanVoiceOption('voice7', 'adhan_07_full', 'adhan_07_takbeer',
      'Noureddine Hamza Al-Maghribi'),
  AdhanVoiceOption(
      'voice8', 'adhan_08_full', 'adhan_08_takbeer', 'Mohammed Rammal'),
];


/// How the before-iqama alert makes itself noticed.
enum IqamaAlertSound { sound, vibrate, silent }

// Global, in-memory prayer configuration. Mirrors the pattern already used by
// kStartOfWeek: a mutable value every screen reads directly, loaded once at
// startup and persisted whenever it changes.
class PrayerSettings {
  static double latitude = 25.3157001;
  static double longitude = 51.8788493;
  static String cityName = 'Doha';
  static CalculationMethod calculationMethod = CalculationMethod.qatar;
  static Madhab madhab = Madhab.shafi;
  static PrayerAdjustments adjustments = PrayerAdjustments();
  // Method, madhab and high-latitude rule follow the chosen city's country.
  static bool autoSettings = true;
  // A published local timetable that replaces the method settings.
  static String? profile;
  // Only used when calculationMethod is `other`.
  static double? customFajrAngle;
  static double? customIshaAngle;
  static HighLatitudeRule highLatitudeRule =
      HighLatitudeRule.middle_of_the_night;
  static bool remindersEnabled = false;
  // A heads-up shortly before each iqama.
  static bool iqamaAlertEnabled = false;
  static const kDefaultIqamaAlertMinutes = 5;
  static int iqamaAlertMinutes = kDefaultIqamaAlertMinutes;
  static IqamaAlertSound iqamaAlertSound = IqamaAlertSound.sound;
  static List<PrayerNotifyMode> prayerModes =
      List.filled(5, PrayerNotifyMode.notify);
  // Minutes from each adhan to its iqama, Fajr to Isha. Typical values;
  // mosques differ, so the prayer times screen lets the user change them.
  static const kDefaultIqamaMinutes = [25, 20, 20, 10, 20];
  static List<int> iqamaMinutes = List.of(kDefaultIqamaMinutes);
  // Minutes after each iqama before asking "did you pray?". Maghrib's is
  // shorter, as is the prayer and its window.
  static const kDefaultReminderMinutes = [15, 15, 15, 10, 15];
  static List<int> reminderMinutes = List.of(kDefaultReminderMinutes);

  /// From a prayer's adhan to its "did you pray?" reminder.
  static Duration reminderDelay(int prayerIndex) => Duration(
      minutes:
          iqamaMinutes[prayerIndex] + reminderMinutes[prayerIndex]);
  static String adhanVoiceId = kAdhanVoices.first.id;
  static AdhanVoiceOption get adhanVoice => kAdhanVoices.firstWhere(
      (v) => v.id == adhanVoiceId,
      orElse: () => kAdhanVoices.first);
  // Whether Adhan playback stops after the takbeer or plays the full
  // recording — applies to whichever voice is selected above.
  static bool adhanTakbeerOnly = false;

  static const _kLat = 'PrayerLatitude';
  static const _kLon = 'PrayerLongitude';
  static const _kCity = 'PrayerCity';
  static const _kMethod = 'PrayerCalculationMethod';
  static const _kMadhab = 'PrayerMadhab';
  static const _kAdjFajr = 'PrayerAdjFajr';
  static const _kAdjDhuhr = 'PrayerAdjDhuhr';
  static const _kAdjAsr = 'PrayerAdjAsr';
  static const _kAdjMaghrib = 'PrayerAdjMaghrib';
  static const _kAdjIsha = 'PrayerAdjIsha';
  static const _kRemindersEnabled = 'PrayerRemindersEnabled';
  static const _kIqamaAlert = 'PrayerIqamaAlert';
  static const _kIqamaAlertMinutes = 'PrayerIqamaAlertMinutes';
  static const _kIqamaAlertSound = 'PrayerIqamaAlertSound';
  static const _kPrayerModes = 'PrayerNotifyModes';
  static const _kAdhanVoice = 'AdhanVoice';
  static const _kIqama = 'PrayerIqamaOffsets';
  static const _kAdhanTakbeerOnly = 'AdhanTakbeerOnly';
  static const _kReminderMinutes = 'PrayerReminderMinutes';
  static const _kAuto = 'PrayerAutoSettings';
  static const _kProfile = 'PrayerProfile';
  static const _kFajrAngle = 'PrayerFajrAngle';
  static const _kIshaAngle = 'PrayerIshaAngle';
  static const _kHighLatitude = 'PrayerHighLatitudeRule';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    latitude = prefs.getDouble(_kLat) ?? latitude;
    longitude = prefs.getDouble(_kLon) ?? longitude;
    cityName = prefs.getString(_kCity) ?? cityName;

    final methodName = prefs.getString(_kMethod);
    if (methodName != null) {
      calculationMethod = CalculationMethod.values.firstWhere(
          (m) => m.name == methodName,
          orElse: () => calculationMethod);
    }

    final madhabName = prefs.getString(_kMadhab);
    if (madhabName != null) {
      madhab = Madhab.values
          .firstWhere((m) => m.name == madhabName, orElse: () => madhab);
    }

    // Installs that already saved a method keep it until they pick a city.
    autoSettings = prefs.getBool(_kAuto) ?? methodName == null;
    profile = prefs.getString(_kProfile);
    customFajrAngle = prefs.getDouble(_kFajrAngle);
    customIshaAngle = prefs.getDouble(_kIshaAngle);
    final ruleName = prefs.getString(_kHighLatitude);
    if (ruleName != null) {
      highLatitudeRule = HighLatitudeRule.values.firstWhere(
          (r) => r.name == ruleName,
          orElse: () => highLatitudeRule);
    }

    adjustments = PrayerAdjustments(
      fajr: prefs.getInt(_kAdjFajr) ?? 0,
      dhuhr: prefs.getInt(_kAdjDhuhr) ?? 0,
      asr: prefs.getInt(_kAdjAsr) ?? 0,
      maghrib: prefs.getInt(_kAdjMaghrib) ?? 0,
      isha: prefs.getInt(_kAdjIsha) ?? 0,
    );

    remindersEnabled = prefs.getBool(_kRemindersEnabled) ?? false;
    iqamaAlertEnabled = prefs.getBool(_kIqamaAlert) ?? false;
    iqamaAlertMinutes =
        prefs.getInt(_kIqamaAlertMinutes) ?? kDefaultIqamaAlertMinutes;
    iqamaAlertSound = IqamaAlertSound.values.asNameMap()[
            prefs.getString(_kIqamaAlertSound)] ??
        IqamaAlertSound.sound;

    final modeIndexes = prefs.getStringList(_kPrayerModes);
    if (modeIndexes != null && modeIndexes.length == 5) {
      prayerModes = modeIndexes
          .map((i) => PrayerNotifyMode.values[int.parse(i)])
          .toList();
    }

    final iqama = prefs.getStringList(_kIqama);
    if (iqama != null && iqama.length == 5) {
      iqamaMinutes = [
        for (var i = 0; i < 5; i++)
          int.tryParse(iqama[i]) ?? kDefaultIqamaMinutes[i]
      ];
    }

    final delays = prefs.getStringList(_kReminderMinutes);
    if (delays != null && delays.length == 5) {
      reminderMinutes = [
        for (var i = 0; i < 5; i++)
          int.tryParse(delays[i]) ?? kDefaultReminderMinutes[i]
      ];
    }

    adhanVoiceId = prefs.getString(_kAdhanVoice) ?? adhanVoiceId;
    adhanTakbeerOnly =
        prefs.getBool(_kAdhanTakbeerOnly) ?? adhanTakbeerOnly;
  }

  static Future<void> setPrayerMode(int prayerIndex, PrayerNotifyMode mode) async {
    prayerModes[prayerIndex] = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kPrayerModes,
        prayerModes.map((m) => m.index.toString()).toList());
  }

  static Future<void> setIqamaMinutes(int prayerIndex, int minutes) async {
    iqamaMinutes[prayerIndex] = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _kIqama, iqamaMinutes.map((m) => '$m').toList());
  }

  static Future<void> setIqamaAlertMinutes(int minutes) async {
    iqamaAlertMinutes = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kIqamaAlertMinutes, minutes);
  }

  static Future<void> setReminderMinutes(int prayerIndex, int minutes) async {
    reminderMinutes[prayerIndex] = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _kReminderMinutes, reminderMinutes.map((m) => '$m').toList());
  }

  static Future<void> setAdhanVoice(AdhanVoiceOption voice) async {
    adhanVoiceId = voice.id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAdhanVoice, voice.id);
  }

  static Future<void> setAdhanTakbeerOnly(bool value) async {
    adhanTakbeerOnly = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAdhanTakbeerOnly, value);
  }

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kLat, latitude);
    await prefs.setDouble(_kLon, longitude);
    await prefs.setString(_kCity, cityName);
    await prefs.setString(_kMethod, calculationMethod.name);
    await prefs.setString(_kMadhab, madhab.name);
    await prefs.setBool(_kAuto, autoSettings);
    if (profile == null) {
      await prefs.remove(_kProfile);
    } else {
      await prefs.setString(_kProfile, profile!);
    }
    await prefs.setString(_kHighLatitude, highLatitudeRule.name);
    if (customFajrAngle != null && customIshaAngle != null) {
      await prefs.setDouble(_kFajrAngle, customFajrAngle!);
      await prefs.setDouble(_kIshaAngle, customIshaAngle!);
    }
    await prefs.setInt(_kAdjFajr, adjustments.fajr);
    await prefs.setInt(_kAdjDhuhr, adjustments.dhuhr);
    await prefs.setInt(_kAdjAsr, adjustments.asr);
    await prefs.setInt(_kAdjMaghrib, adjustments.maghrib);
    await prefs.setInt(_kAdjIsha, adjustments.isha);
  }

  static Future<void> setRemindersEnabled(bool value) async {
    remindersEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kRemindersEnabled, value);
  }

  static Future<void> setIqamaAlertSound(IqamaAlertSound value) async {
    iqamaAlertSound = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kIqamaAlertSound, value.name);
  }

  static Future<void> setIqamaAlertEnabled(bool value) async {
    iqamaAlertEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIqamaAlert, value);
  }

  static void applyPlace(String countryCode, double lat, double lon) {
    applyCountry(countryCode);
    profile = localTimetableFor(countryCode, lat, lon);
    // That mosque's timetable uses the Hanafi Asr.
    if (profile == birminghamCentral) madhab = Madhab.hanafi;
  }

  static DayTimes timesFor(DateTime date) {
    final at = Coordinates(latitude, longitude);
    final local = localTimes(profile, date,
        latitude: latitude,
        longitude: longitude,
        madhab: madhab,
        adjustments: adjustments);
    if (local != null) return local;
    final t = PrayerTimes(at, DateComponents.from(date), getParameters());
    return DayTimes(
      fajr: t.fajr,
      sunrise: t.sunrise,
      dhuhr: t.dhuhr,
      asr: t.asr,
      maghrib: t.maghrib,
      isha: t.isha,
    );
  }

  static void applyCountry(String countryCode) {
    profile = null;
    final choice = countryMethodFor(countryCode);
    calculationMethod = choice.method;
    customFajrAngle = choice.fajrAngle;
    customIshaAngle = choice.ishaAngle;
    madhab = choice.madhab;
    highLatitudeRule = highLatitudeRuleFor(choice);
  }

  static CalculationParameters getParameters() {
    final params = calculationMethod == CalculationMethod.other &&
            customFajrAngle != null &&
            customIshaAngle != null
        ? CalculationParameters(
            fajrAngle: customFajrAngle!, ishaAngle: customIshaAngle)
        : calculationMethod.getParameters();
    if (params.ishaAngle != null) params.highLatitudeRule = highLatitudeRule;
    params.madhab = madhab;
    params.adjustments = adjustments;
    return params;
  }
}
