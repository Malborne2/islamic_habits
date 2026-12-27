import 'dart:isolate';
import 'dart:ui';

import 'package:android_intent_plus/android_intent.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart'
    show ValueNotifier, debugPrint, visibleForTesting;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/components/habit_button.dart' show Status;
import 'package:islamic_habits/utility/constants.dart';
import 'package:islamic_habits/utility/data_access_object.dart';
import 'package:islamic_habits/utility/fasting.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/habit_name_localizer.dart';
import 'package:islamic_habits/utility/language_settings.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';
import 'package:islamic_habits/utility/ramadan.dart';

// dart:developer's log() never reliably reaches adb logcat on this project's
// builds (confirmed empirically — tried it first, found zero output even
// with verbose logcat captures), which is why every earlier diagnostic
// logging pass here looked like it produced nothing. debugPrint() goes
// through Flutter's own stdout bridge (tag "flutter"), which does show up,
// in debug *and* release builds.
void _log(String message) => debugPrint('[NotificationService] $message');

const String _kChannelId = 'prayer_reminders';
const String _kTestReminderPayload = '__test_reminder__';
// Android remembers a channel's sound by channel ID: deleting the channel and
// recreating it under the same ID keeps the *old* sound, so a "Takbeer only"
// switch had no effect and the full adhan kept playing. Each voice/Takbeer
// combination therefore gets its own channel ID, and the previous variant is
// deleted, which leaves exactly one "Prayer Adhan" entry in system settings.
const String _kAdhanChannelPrefix = 'prayer_adhan_';
const String _kAdhanChannelId = 'prayer_adhan';
const String _kHabitReminderChannelId = 'habit_reminders';
// The before-iqama alert. A channel's sound is fixed too, so each choice has
// its own channel.
const String _kIqamaChannelPrefix = 'prayer_iqama_';
const String _kIqamaSoundResource = 'iqama_alert';
const String _kHabitReminderPayloadPrefix = 'habit_reminder:';
// Reserved ID range for per-habit reminders. Prayer notifications stay below it
// (see _kPrayerIdStride), as does the Settings test, 99. Each habit owns
// _kHabitReminderIdStride consecutive IDs so it can hold one slot per selected
// weekday or a rolling window of interval occurrences.
const int _kHabitReminderIdBase = 1000;
const int _kHabitReminderIdStride = 64;
// The two reminders before Ramadan, clear of every range above.
const int _kRamadanWeekId = 200000;
const int _kRamadanEveId = 200001;
const String _kRamadanPayload = 'ramadan';
// Android's local-notification scheduler can only repeat daily or weekly, so
// habits that run every N days get their upcoming occurrences as one-shots.
// The window is refreshed whenever reminders are rescheduled.
const int _kRepeatingReminderHorizon = 30;
// Prayer notifications are set up this many days ahead, so they keep coming
// when the app isn't opened for a while.
const int _kPrayerScheduleDays = 7;
// Each calendar day owns a block of IDs: blocks repeat every ten days, which is
// longer than the window above, so today's ID is the same however long ago it
// was scheduled. Within a block, reminders are 0-4, adhans 10-14 and iqama
// alerts 20-24.
const int _kPrayerDaySlots = 10;
const int _kPrayerIdStride = 100;
const String _kHabitUpdatePortName = 'islamic_habits_habit_updates';

@visibleForTesting
class HabitReminderOccurrence {
  final int slot;
  final tz.TZDateTime date;
  final DateTimeComponents? repeat;
  // For the fasting habit: the day of the fast, the one after [date].
  final DateTime? fastDay;

  const HabitReminderOccurrence({
    required this.slot,
    required this.date,
    this.repeat,
    this.fastDay,
  });
}

// Notification actions that arrive while the app isn't foregrounded are
// handled on a background isolate. Its statics (including habitDataRevision)
// are separate from the UI isolate's, so it needs to message the UI isolate
// over a named port after writing to the database.
bool _isBackgroundResponse = false;

String _adhanSoundResource(AdhanVoiceOption voice, bool takbeerOnly) =>
    takbeerOnly ? voice.takbeerResource : voice.fullResource;

// One channel per voice/Takbeer combination. See _kAdhanChannelPrefix.
String _adhanChannelIdFor(AdhanVoiceOption voice, bool takbeerOnly) =>
    '$_kAdhanChannelPrefix${voice.id}_${takbeerOnly ? 'takbeer' : 'full'}';

final FlutterLocalNotificationsPlugin _notificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Resolves the same locale the app's UI is currently showing, without a
// BuildContext (notifications are scheduled from outside the widget tree).
// Android lays out the notification text itself, so an Arabic string here
// renders right-to-left automatically — no extra RTL handling needed.
Future<AppLocalizations> _currentLocalizations() async {
  Locale locale = LanguageSettings.locale ?? PlatformDispatcher.instance.locale;
  if (!kSupportedLocales.any((l) => l.languageCode == locale.languageCode)) {
    locale = const Locale('en');
  } else {
    locale = Locale(locale.languageCode);
  }
  return AppLocalizations.delegate.load(locale);
}

String _localizedPrayerName(AppLocalizations l10n, int index) {
  const names = [
    'prayerFajr',
    'prayerDhuhr',
    'prayerAsr',
    'prayerMaghrib',
    'prayerIsha',
  ];
  switch (names[index]) {
    case 'prayerFajr':
      return l10n.prayerFajr;
    case 'prayerDhuhr':
      return l10n.prayerDhuhr;
    case 'prayerAsr':
      return l10n.prayerAsr;
    case 'prayerMaghrib':
      return l10n.prayerMaghrib;
    default:
      return l10n.prayerIsha;
  }
}

// Reminders fire shortly after each prayer's iqama, asking
// whether the prayer was performed; answering Yes/No marks that habit's
// data for today directly, without opening the app.
class NotificationService {
  // Bumped whenever a notification action writes habit data. Screens that
  // hold an in-memory Habit list listen to this and reload from the database,
  // so a Yes/No tapped on the notification shows up immediately without
  // needing an app restart.
  static final ValueNotifier<int> habitDataRevision = ValueNotifier<int>(0);

  /// The azkar set of a reminder that was tapped, until a screen opens it.
  static final ValueNotifier<String?> azkarToOpen = ValueNotifier<String?>(null);

  /// Set when a reminder before Ramadan was tapped, until a screen opens it.
  static final ValueNotifier<bool> ramadanToOpen = ValueNotifier<bool>(false);

  static Future<void> _openFromReminder(String? payload) async {
    if (payload == _kRamadanPayload) ramadanToOpen.value = true;
    if (payload == null || !payload.startsWith(_kHabitReminderPayloadPrefix)) {
      return;
    }
    final id =
        int.tryParse(payload.substring(_kHabitReminderPayloadPrefix.length));
    final habits = await HabitDao().getAll();
    for (final habit in habits) {
      if (habit.id == id && habit.azkarSet != null) {
        azkarToOpen.value = habit.azkarSet;
      }
    }
  }

  static ReceivePort? _habitUpdatePort;
  static bool _habitUpdatePortRegistered = false;

  // Listens for "habit data changed" messages sent by a background-isolate
  // notification action. The port is kept alive for the app's lifetime.
  static void _ensureHabitUpdatePort() {
    if (_habitUpdatePortRegistered) return;
    final existing = IsolateNameServer.lookupPortByName(_kHabitUpdatePortName);
    if (existing != null) {
      IsolateNameServer.removePortNameMapping(_kHabitUpdatePortName);
    }
    _habitUpdatePort = ReceivePort();
    _habitUpdatePort!.listen((message) async {
      try {
        if (message is Map) {
          final actionId = message['actionId'];
          if (actionId is! String) return;
          bool recorded = false;
          if (message['type'] == 'habit') {
            final habitId = message['habitId'];
            if (habitId is int) {
              recorded = await _recordHabitReminderResponse(habitId, actionId);
            }
          } else {
            final prayerName = message['prayerName'];
            if (prayerName is String) {
              recorded = await _recordHabitResponse(prayerName, actionId);
            }
          }
          if (recorded) habitDataRevision.value++;
        }
      } catch (e) {
        _log('Failed applying forwarded habit response: $e');
      }
    });
    IsolateNameServer.registerPortWithName(
        _habitUpdatePort!.sendPort, _kHabitUpdatePortName);
    _habitUpdatePortRegistered = true;
  }

  static bool _timeZoneReady = false;
  static Future<void> _sync = Future<void>.value();

  static Future<void> _configureTimeZone() async {
    tz.initializeTimeZones();
    // Without this, tz.local silently stays UTC, so every zonedSchedule
    // below computes the wrong wall-clock instant — in most timezones that
    // instant is already in the past by the time it's scheduled, so the
    // notification is just dropped, which is why reminders never fired
    // despite scheduling appearing to succeed.
    try {
      final deviceTimeZone =
          (await FlutterTimezone.getLocalTimezone()).identifier;
      // Some Android builds still report the old (renamed) IANA name, which
      // the timezone package can no longer resolve. Map the common ones to
      // their current names before giving up and staying on UTC.
      const aliases = <String, String>{
        'Europe/Kiev': 'Europe/Kyiv',
        'Asia/Calcutta': 'Asia/Kolkata',
        'Asia/Katmandu': 'Asia/Kathmandu',
        'Asia/Rangoon': 'Asia/Yangon',
        'America/Godthab': 'America/Nuuk',
      };
      final resolvedName = aliases[deviceTimeZone] ?? deviceTimeZone;
      tz.setLocalLocation(tz.getLocation(resolvedName));
      _log('Resolved device timezone: $deviceTimeZone '
          '($resolvedName, tz.local=${tz.local.name})');
    } catch (e) {
      // Falls back to UTC if the platform can't report a timezone; better
      // than crashing, though reminder times will be off until this works.
      _log('Failed to resolve device timezone, staying on UTC: $e');
    }
    _timeZoneReady = true;
  }

  static Future<void> initialize() async {
    _ensureHabitUpdatePort();
    await _configureTimeZone();
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _notificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _handleResponse,
      onDidReceiveBackgroundNotificationResponse: _handleBackgroundResponse,
    );
    final canExact = await _androidPlugin()?.canScheduleExactNotifications();
    _log('canScheduleExactNotifications: $canExact');
    await createChannels();
    await _deleteLegacyChannels();
    // A tap that started the app never reaches the response callback.
    final launch =
        await _notificationsPlugin.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if (launch?.didNotificationLaunchApp == true &&
        response?.notificationResponseType ==
            NotificationResponseType.selectedNotification) {
      await _openFromReminder(response!.payload);
    }
  }

  /// Creating a channel again renames it, so this also follows a language
  /// change.
  static Future<void> createChannels() async {
    await _createReminderChannel();
    await _createHabitReminderChannel();
    await ensureAdhanChannelMatchesSettings();
    await ensureIqamaChannelMatchesSettings();
  }

  static AndroidNotificationChannel _iqamaChannel(AppLocalizations l10n) {
    final choice = PrayerSettings.iqamaAlertSound;
    final audible = choice == IqamaAlertSound.sound;
    return AndroidNotificationChannel(
      '$_kIqamaChannelPrefix${choice.name}',
      l10n.iqamaAlertLabel,
      importance: choice == IqamaAlertSound.silent
          ? Importance.low
          : Importance.high,
      playSound: audible,
      sound: audible
          ? const RawResourceAndroidNotificationSound(_kIqamaSoundResource)
          : null,
      enableVibration: choice != IqamaAlertSound.silent,
    );
  }

  /// Leaves one "Before iqama" entry in system settings, for the chosen sound.
  static Future<void> ensureIqamaChannelMatchesSettings() async {
    final plugin = _androidPlugin();
    if (plugin == null) return;
    try {
      final wanted = _iqamaChannel(await _currentLocalizations());
      final existing = await plugin.getNotificationChannels() ??
          const <AndroidNotificationChannel>[];
      for (final channel in existing) {
        if (channel.id.startsWith(_kIqamaChannelPrefix) &&
            channel.id != wanted.id) {
          await plugin.deleteNotificationChannel(channelId: channel.id);
        }
      }
      await plugin.createNotificationChannel(wanted);
    } catch (e) {
      _log('Failed preparing before-iqama channel: $e');
    }
  }

  // Normally a channel is only created the first time a notification is
  // posted to it, so without this "Prayer reminders" wouldn't show up under
  // the app's notification settings (Settings > Apps > Islamic Habits >
  // Notifications) until a reminder had actually fired at least once.
  static Future<void> _createReminderChannel() async {
    final plugin = _androidPlugin();
    if (plugin == null) return;
    try {
      final l10n = await _currentLocalizations();
      await plugin.createNotificationChannel(AndroidNotificationChannel(
        _kChannelId,
        l10n.channelPrayerReminders,
        description: l10n.channelPrayerRemindersDescription,
        importance: Importance.high,
        playSound: false,
        enableVibration: true,
      ));
    } catch (e) {
      _log('Failed creating reminder channel: $e');
    }
  }

  // Habit reminders have their own channel so they are independent of the
  // global prayer-reminder switch and show up as a separate category in the
  // system notification settings.
  static Future<void> _createHabitReminderChannel() async {
    final plugin = _androidPlugin();
    if (plugin == null) return;
    try {
      final l10n = await _currentLocalizations();
      await plugin.createNotificationChannel(AndroidNotificationChannel(
        _kHabitReminderChannelId,
        l10n.channelHabitReminders,
        description: l10n.channelHabitRemindersDescription,
        importance: Importance.high,
        playSound: false,
        enableVibration: true,
      ));
    } catch (e) {
      _log('Failed creating habit reminder channel: $e');
    }
  }

  // A notification channel's sound is fixed at creation: recreating the same
  // channel ID restores the previous sound rather than replacing it, which is
  // why "Takbeer only" used to keep playing the full adhan. Each voice/Takbeer
  // combination now has its own channel ID, and every other adhan variant is
  // deleted, so system settings still shows exactly one "Prayer Adhan" entry.
  static Future<void> ensureAdhanChannelMatchesSettings() async {
    final plugin = _androidPlugin();
    if (plugin == null) return;
    final voice = PrayerSettings.adhanVoice;
    final takbeerOnly = PrayerSettings.adhanTakbeerOnly;
    final wantedId = _adhanChannelIdFor(voice, takbeerOnly);
    try {
      final existing = await plugin.getNotificationChannels() ??
          const <AndroidNotificationChannel>[];
      for (final channel in existing) {
        final isAdhanChannel = channel.id == _kAdhanChannelId ||
            channel.id.startsWith(_kAdhanChannelPrefix);
        if (isAdhanChannel && channel.id != wantedId) {
          await plugin.deleteNotificationChannel(channelId: channel.id);
        }
      }
      final l10n = await _currentLocalizations();
      await plugin.createNotificationChannel(AndroidNotificationChannel(
        wantedId,
        l10n.channelAdhan,
        description: l10n.channelAdhanDescription,
        importance: Importance.high,
        sound: RawResourceAndroidNotificationSound(
            _adhanSoundResource(voice, takbeerOnly)),
      ));
      _log('Adhan channel ready: $wantedId '
          '(voice=${voice.id}, takbeerOnly=$takbeerOnly)');
    } catch (e) {
      _log('Failed preparing adhan channel: $e');
    }
  }

  // Android keeps a notification channel until the app explicitly deletes it,
  // so channels created by older builds (one per adhan voice) remain listed
  // under the app's notification settings even though this build only uses
  // the fixed channels above. Remove every other channel so the system
  // settings screen shows exactly "Prayer Adhan", "Prayer reminders" and
  // "Habit reminders".
  static Future<void> _deleteLegacyChannels() async {
    final plugin = _androidPlugin();
    if (plugin == null) return;
    try {
      final channels = await plugin.getNotificationChannels() ??
          const <AndroidNotificationChannel>[];
      final legacyGroupIds = <String>{};
      for (final channel in channels) {
        if (channel.id == _kChannelId ||
            channel.id == _kAdhanChannelId ||
            channel.id.startsWith(_kAdhanChannelPrefix) ||
            channel.id.startsWith(_kIqamaChannelPrefix) ||
            channel.id == _kHabitReminderChannelId) {
          continue;
        }
        if (channel.groupId != null) {
          legacyGroupIds.add(channel.groupId!);
        }
        await plugin.deleteNotificationChannel(channelId: channel.id);
        _log('Deleted legacy notification channel: ${channel.id}');
      }
      // The old per-voice channels were also grouped; deleting the channels
      // leaves the empty group behind in the system notification settings.
      for (final groupId in legacyGroupIds) {
        await plugin.deleteNotificationChannelGroup(groupId: groupId);
        _log('Deleted legacy notification channel group: $groupId');
      }
    } catch (e) {
      _log('Failed deleting legacy notification channels: $e');
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? _androidPlugin() =>
      _notificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  static Future<bool> requestPermission() async {
    final granted = await _androidPlugin()?.requestNotificationsPermission();
    return granted ?? false;
  }

  // Many OEMs (Xiaomi, Samsung, etc.) aggressively kill background alarms
  // for apps that aren't exempted from battery optimization, even when the
  // alarm itself is scheduled correctly. This opens the system dialog that
  // lets the user exempt the app directly; there's no way to do this
  // silently, and no reliable way to check whether it's already granted.
  static Future<void> requestIgnoreBatteryOptimizations() async {
    const intent = AndroidIntent(
      action: 'android.settings.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS',
      data: 'package:com.islamic.habits',
    );
    await intent.launch();
  }

  // On Android 12+, alarms scheduled without this get silently downgraded
  // to "inexact", which Doze can delay by a long, unpredictable margin —
  // not acceptable for a 30-minutes-after-prayer reminder. This opens the
  // system "Alarms & reminders" screen so the user can grant it directly.
  // Returns the granted state so the caller can tell the user something —
  // when it's already granted, the plugin resolves immediately without
  // showing any system UI, which otherwise looks like the button does
  // nothing at all.
  static Future<bool> requestExactAlarmPermission() async {
    final plugin = _androidPlugin();
    final result = await plugin?.requestExactAlarmsPermission();
    _log('requestExactAlarmsPermission result: $result');
    return result ?? false;
  }

  static Future<bool> notificationsEnabled() async =>
      await _androidPlugin()?.areNotificationsEnabled() ?? true;

  static Future<bool> exactAlarmsAllowed() async =>
      await _androidPlugin()?.canScheduleExactNotifications() ?? true;

  /// Asks for the permission, and opens the app's notification settings when
  /// Android no longer shows the question.
  static Future<void> turnOnNotifications() async {
    if (await requestPermission()) return;
    await const AndroidIntent(
      action: 'android.settings.APP_NOTIFICATION_SETTINGS',
      arguments: {'android.provider.extra.APP_PACKAGE': 'com.islamic.habits'},
    ).launch();
  }

  static int _prayerDaySlot(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay %
      _kPrayerDaySlots;

  @visibleForTesting
  static int prayerReminderId(DateTime date, int prayer) =>
      _prayerDaySlot(date) * _kPrayerIdStride + prayer;

  @visibleForTesting
  static int adhanId(DateTime date, int prayer) =>
      prayerReminderId(date, 10 + prayer);

  @visibleForTesting
  static int iqamaAlertId(DateTime date, int prayer) =>
      prayerReminderId(date, 20 + prayer);

  /// When to say that the iqama is coming, or null where it follows the adhan
  /// too closely for that.
  @visibleForTesting
  static DateTime? iqamaAlertTime(DateTime adhan, int iqamaMinutes) {
    final after = iqamaMinutes - PrayerSettings.iqamaAlertMinutes;
    return after < 0 ? null : adhan.add(Duration(minutes: after));
  }

  // Cancels pending prayer notifications. IDs listed in [preserveIds] are
  // left untouched so a notification that has already been delivered stays
  // visible when the app reschedules (e.g. on resume right after it fired).
  static Future<void> cancelAllPrayerReminders({
    Set<int> preserveIds = const <int>{},
  }) async {
    final pending = await _notificationsPlugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id < _kPrayerDaySlots * _kPrayerIdStride &&
          !preserveIds.contains(request.id)) {
        await _notificationsPlugin.cancel(id: request.id);
      }
    }
  }

  // Schedules the coming days' prayers. The two notification types are
  // independent:
  //   - Adhan: controlled by the per-prayer bell; only PrayerNotifyMode.adhan
  //     schedules it, at the prayer time.
  //   - "Did you pray?" reminder: controlled ONLY by the global
  //     PrayerSettings.remindersEnabled switch, reminderDelay after every
  //     adhan, regardless of that prayer's bell mode.
  // Called whenever the app starts or resumes and when a setting changes.
  // Updates run one at a time, like onTodayLogged's.
  static Future<void> schedulePrayerNotifications() {
    final run = _sync.then((_) => _schedulePrayerDays());
    _sync = run.catchError((Object e) {
      _log('Could not schedule prayer notifications: $e');
    });
    return run;
  }

  static Future<void> _schedulePrayerDays() async {
    // Notifications that are already posted must survive this reschedule.
    // Otherwise opening the app a few seconds after a reminder fires would
    // cancel it (and then skip re-adding it because its time has passed).
    Set<int> activeIds = const <int>{};
    try {
      activeIds = (await _notificationsPlugin.getActiveNotifications())
          .map((n) => n.id)
          .whereType<int>()
          .toSet();
    } catch (e) {
      _log('Could not read active notifications: $e');
    }
    await cancelAllPrayerReminders(preserveIds: activeIds);

    final scheduleMode = await _scheduleMode();
    final now = DateTime.now();
    _log('schedulePrayerNotifications: using $scheduleMode, now=$now, '
        'tz.local=${tz.local.name}');
    if (PrayerSettings.prayerModes.contains(PrayerNotifyMode.adhan)) {
      await ensureAdhanChannelMatchesSettings();
    }
    if (PrayerSettings.iqamaAlertEnabled) {
      await ensureIqamaChannelMatchesSettings();
    }

    final l10n = await _currentLocalizations();
    for (var day = 0; day < _kPrayerScheduleDays; day++) {
      final date = DateTime(now.year, now.month, now.day + day);
      final times = _prayerTimesOn(date);
      // A prayer that is already ticked or answered needs no "did you pray?".
      final logged = await _prayersLogged(date);

      for (var i = 0; i < times.length; i++) {
        // Adhan at the prayer time, driven by the per-prayer bell.
        if (PrayerSettings.prayerModes[i] == PrayerNotifyMode.adhan &&
            times[i].isAfter(now)) {
          try {
            await _scheduleAdhan(
                adhanId(date, i), i, times[i], scheduleMode, l10n);
          } catch (e) {
            // No audio file bundled for this voice (see
            // android/app/ADHAN_AUDIO_README.md): skip just this one rather
            // than aborting the rest.
            _log('${kPrayersNames[i]} $date: adhan schedule FAILED: $e');
          }
        }

        // Before the iqama, gated only by its own switch.
        if (PrayerSettings.iqamaAlertEnabled && !logged.contains(i)) {
          final alert =
              iqamaAlertTime(times[i], PrayerSettings.iqamaMinutes[i]);
          if (alert != null && alert.isAfter(now)) {
            await _scheduleIqamaAlert(date, i, alert, scheduleMode, l10n);
          }
        }

        // "Did you pray?", gated only by the global switch.
        if (!PrayerSettings.remindersEnabled || logged.contains(i)) continue;
        final time = times[i].add(PrayerSettings.reminderDelay(i));
        if (!time.isAfter(now)) continue;
        await _schedulePrayerReminder(date, i, time, scheduleMode, l10n);
      }
    }
  }

  static List<DateTime> _prayerTimesOn(DateTime date) {
    final times = PrayerSettings.timesFor(date);
    return [
      times.fajr,
      times.dhuhr,
      times.asr,
      times.maghrib,
      times.isha,
    ];
  }

  static Future<void> _scheduleAdhan(int id, int i, DateTime time,
      AndroidScheduleMode scheduleMode, AppLocalizations l10n) async {
    final voice = PrayerSettings.adhanVoice;
    final takbeerOnly = PrayerSettings.adhanTakbeerOnly;
    await _notificationsPlugin.zonedSchedule(
      id: id,
      title: l10n.notificationPrayerTimeTitle,
      body: l10n.notificationPrayerTimeBody(_localizedPrayerName(l10n, i)),
      scheduledDate: tz.TZDateTime.from(time, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _adhanChannelIdFor(voice, takbeerOnly),
          l10n.channelAdhan,
          channelDescription: l10n.channelAdhanDescription,
          importance: Importance.high,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound(
              _adhanSoundResource(voice, takbeerOnly)),
        ),
      ),
      androidScheduleMode: scheduleMode,
    );
  }

  /// The canonical English prayer name, so it matches the stored habit, and
  /// the day asked about, so a late answer still lands on the right one.
  @visibleForTesting
  static String prayerPayload(int prayer, DateTime date) =>
      '${kPrayersNames[prayer]}|${DateFormat('yyyy-MM-dd').format(date)}';

  @visibleForTesting
  static ({String prayer, DateTime? date}) parsePrayerPayload(String payload) {
    final parts = payload.split('|');
    return (
      prayer: parts.first,
      date: parts.length > 1 ? DateTime.tryParse(parts[1]) : null,
    );
  }

  static Future<void> _schedulePrayerReminder(DateTime date, int i,
      DateTime time, AndroidScheduleMode scheduleMode, AppLocalizations l10n) async {
    final displayName = _localizedPrayerName(l10n, i);
    await _notificationsPlugin.zonedSchedule(
      id: prayerReminderId(date, i),
      title: l10n.notificationReminderTitle,
      body: l10n.notificationReminderBody(displayName),
      scheduledDate: tz.TZDateTime.from(time, tz.local),
      notificationDetails: _prayerReminderDetails(l10n),
      androidScheduleMode: scheduleMode,
      payload: prayerPayload(i, date),
    );
  }

  static Future<void> _scheduleIqamaAlert(DateTime date, int i, DateTime time,
      AndroidScheduleMode scheduleMode, AppLocalizations l10n) async {
    final channel = _iqamaChannel(l10n);
    await _notificationsPlugin.zonedSchedule(
      id: iqamaAlertId(date, i),
      title: l10n.notificationIqamaTitle,
      body: l10n.notificationIqamaBody(
          _localizedPrayerName(l10n, i), PrayerSettings.iqamaAlertMinutes),
      scheduledDate: tz.TZDateTime.from(time, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          importance: channel.importance,
          priority: channel.importance == Importance.low
              ? Priority.low
              : Priority.high,
          playSound: channel.playSound,
          sound: channel.sound,
          enableVibration: channel.enableVibration,
        ),
      ),
      androidScheduleMode: scheduleMode,
    );
  }

  static NotificationDetails _prayerReminderDetails(AppLocalizations l10n) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _kChannelId,
          l10n.channelPrayerReminders,
          channelDescription: l10n.channelPrayerRemindersDescription,
          importance: Importance.high,
          priority: Priority.high,
          // The reminder is vibration-only; adhan mode (when enabled for
          // a prayer) plays the reciter at prayer time instead.
          playSound: false,
          enableVibration: true,
          actions: <AndroidNotificationAction>[
            AndroidNotificationAction('yes', l10n.notificationYes,
                cancelNotification: true),
            AndroidNotificationAction('no', l10n.notificationNo,
                cancelNotification: true),
          ],
        ),
      );

  static Future<Set<int>> _prayersLogged(DateTime date) async {
    try {
      final habits = await HabitDao().getActive();
      return {
        for (var i = 0; i < kPrayersNames.length; i++)
          if (habits.any((h) =>
              h.name == '${kPrayersNames[i]} Prayer' && h.hasData(date)))
            i,
      };
    } catch (e) {
      _log('Could not read logged prayers: $e');
      return const <int>{};
    }
  }

  static Future<AndroidScheduleMode> _scheduleMode() async =>
      await _androidPlugin()?.canScheduleExactNotifications() == true
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

  /// Completes when the reminder updates started by [onTodayLogged] are done.
  static Future<void> get pendingSync => _sync;

  /// Brings the reminders in line with what was just logged (or unlogged) for
  /// today: a finished habit's reminder is removed, an undone one comes back.
  /// Updates run one at a time, so quick taps can't interleave.
  static void onTodayLogged(Habit habit) {
    _sync = _sync.then((_) async {
      try {
        if (!_timeZoneReady) await _configureTimeZone();
        await _syncPrayerReminder(habit);
        await _syncHabitReminder(habit);
      } catch (e) {
        _log('Could not update reminders for "${habit.name}": $e');
      }
    });
  }

  static Future<void> _syncPrayerReminder(Habit habit) async {
    final i = kPrayersNames.indexWhere((p) => habit.name == '$p Prayer');
    if (i < 0) return;
    final now = DateTime.now();
    if (habit.hasData(now)) {
      await _notificationsPlugin.cancel(id: prayerReminderId(now, i));
      await _notificationsPlugin.cancel(id: iqamaAlertId(now, i));
      return;
    }
    if (PrayerSettings.iqamaAlertEnabled) {
      final alert = iqamaAlertTime(
          _prayerTimesOn(now)[i], PrayerSettings.iqamaMinutes[i]);
      if (alert != null && alert.isAfter(now)) {
        await _scheduleIqamaAlert(now, i, alert, await _scheduleMode(),
            await _currentLocalizations());
      }
    }
    if (!PrayerSettings.remindersEnabled) return;
    final time = _prayerTimesOn(now)[i].add(PrayerSettings.reminderDelay(i));
    if (time.isBefore(now)) return;
    await _schedulePrayerReminder(
        now, i, time, await _scheduleMode(), await _currentLocalizations());
  }

  static Future<void> _syncHabitReminder(Habit habit) async {
    final id = habit.id;
    if (id == null || !habit.hasReminder || habit.archived) return;
    final done = habit.getStatus(DateTime.now()) == Status.SUCCESS;
    // Cancelling also removes a reminder that is already showing, so only do it
    // for a finished habit, or for interval habits whose slots shift.
    if (done ||
        habit.habitDays == HabitDays.REPEATING ||
        habit.ramadanPlan != null ||
        habit.reminderAfterPrayer != null) {
      for (var slot = 0; slot < _kRepeatingReminderHorizon; slot++) {
        await _notificationsPlugin.cancel(id: _habitReminderId(id, slot));
      }
    }
    await _scheduleHabitReminder(
        habit, await _currentLocalizations(), await _scheduleMode());
  }

  // Clears the previously scheduled habit reminders and schedules them again
  // according to each habit's own schedule: daily habits repeat every day,
  // weekday habits repeat on their selected days, and interval habits get a
  // rolling window of one-shot reminders. Deliberately does not read
  // PrayerSettings.remindersEnabled: habit reminders are independent of the
  // global prayer-reminder setting.
  static Future<void> scheduleHabitReminders() async {
    final plugin = _notificationsPlugin;
    try {
      final pending = await plugin.pendingNotificationRequests();
      for (final request in pending) {
        if (request.id >= _kHabitReminderIdBase &&
            request.id < _kHabitReminderIdBase + 100000) {
          await plugin.cancel(id: request.id);
        }
      }
    } catch (e) {
      _log('Could not clear previous habit reminders: $e');
    }

    // Not getActive: taraweeh reminders are set before the month begins.
    final habits = await HabitDao().getUnarchived();
    final l10n = await _currentLocalizations();
    final scheduleMode = await _scheduleMode();
    _log(
        'scheduleHabitReminders: using $scheduleMode, tz.local=${tz.local.name}');

    for (final habit in habits) {
      await _scheduleHabitReminder(habit, l10n, scheduleMode);
    }
    await _scheduleRamadanReminders(l10n, scheduleMode);
  }

  static Future<void> _scheduleRamadanReminders(
      AppLocalizations l10n, AndroidScheduleMode scheduleMode) async {
    try {
      await _notificationsPlugin.cancel(id: _kRamadanWeekId);
      await _notificationsPlugin.cancel(id: _kRamadanEveId);
      if (!await ramadanRemindersEnabled()) return;
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _kHabitReminderChannelId,
          l10n.channelHabitReminders,
          channelDescription: l10n.channelHabitRemindersDescription,
          importance: Importance.high,
          priority: Priority.high,
          playSound: false,
          enableVibration: true,
        ),
      );
      final reminders = ramadanReminders(tz.TZDateTime.now(tz.local),
          timeOn: (date) => _afterPrayerTime(4, date));
      for (final reminder in reminders) {
        final fajr = DateFormat.jm(l10n.localeName)
            .format(PrayerSettings.timesFor(reminder.first).fajr);
        await _notificationsPlugin.zonedSchedule(
          id: reminder.eve ? _kRamadanEveId : _kRamadanWeekId,
          title: reminder.eve
              ? l10n.notificationRamadanEveTitle
              : l10n.notificationRamadanWeekTitle,
          body: reminder.eve
              ? l10n.notificationRamadanEveBody(fajr)
              : l10n.notificationRamadanWeekBody,
          scheduledDate: reminder.date,
          notificationDetails: details,
          androidScheduleMode: scheduleMode,
          payload: _kRamadanPayload,
        );
        _log('Ramadan reminder scheduled for ${reminder.date}');
      }
    } catch (e) {
      _log('Could not schedule the Ramadan reminders: $e');
    }
  }

  /// A week before the coming Ramadan and on its eve, leaving out what has
  /// passed. [first] is the first day of that Ramadan.
  @visibleForTesting
  static List<({tz.TZDateTime date, bool eve, DateTime first})>
      ramadanReminders(tz.TZDateTime now,
          {required DateTime Function(DateTime date) timeOn}) {
    var first = ramadanFrom(now).first;
    // Once it has begun, the reminders are for the year after.
    if (!first.isAfter(DateTime(now.year, now.month, now.day))) {
      first = ramadanFrom(DateTime(first.year, first.month, first.day + 60))
          .first;
    }
    return [
      for (final before in const [7, 1])
        (
          date: tz.TZDateTime.from(
              timeOn(DateTime(first.year, first.month, first.day - before)),
              tz.local),
          eve: before == 1,
          first: first,
        )
    ].where((reminder) => reminder.date.isAfter(now)).toList();
  }

  static Future<void> _scheduleHabitReminder(Habit habit, AppLocalizations l10n,
      AndroidScheduleMode scheduleMode) async {
    final plugin = _notificationsPlugin;
    final now = tz.TZDateTime.now(tz.local);
    final habitId = habit.id;
    final minutes = habit.reminderMinutes;
    if (!habit.reminderEnabled || habitId == null || minutes == null) {
      return;
    }
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final displayName = localizedHabitNameFromL10n(l10n, habit.name);
    final fasts = habit.fastingOptions;
    // "Yes" would tick today, and the fasting reminder is about tomorrow.
    final actions = habit.type == HabitType.YES_NO && fasts == null
        ? <AndroidNotificationAction>[
            AndroidNotificationAction('yes', l10n.notificationYes,
                cancelNotification: true),
            AndroidNotificationAction('no', l10n.notificationNo,
                cancelNotification: true),
          ]
        : null;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _kHabitReminderChannelId,
        l10n.channelHabitReminders,
        channelDescription: l10n.channelHabitRemindersDescription,
        importance: Importance.high,
        priority: Priority.high,
        playSound: false,
        enableVibration: true,
        actions: actions,
      ),
    );
    final payload = '$_kHabitReminderPayloadPrefix$habitId';
    final doneToday = habit.getStatus(DateTime.now()) == Status.SUCCESS;
    final occurrences = fasts != null
        ? fastingReminderOccurrences(habit, now,
            timeOn: (eve) => habit.reminderAfterPrayer != null
                ? _timeAfterPrayer(habit, eve)
                : DateTime(eve.year, eve.month, eve.day, hour, minute))
        : habit.reminderAfterPrayer != null || habit.ramadanPlan != null
        ? prayerReminderOccurrences(habit, now,
            timeOn: (date) => habit.reminderAfterPrayer != null
                ? _timeAfterPrayer(habit, date)
                : DateTime(date.year, date.month, date.day, hour, minute),
            doneToday: doneToday)
        : habitReminderOccurrences(habit, now, hour, minute,
            doneToday: doneToday);

    for (final occurrence in occurrences) {
      try {
        await plugin.zonedSchedule(
          id: _habitReminderId(habitId, occurrence.slot),
          title: occurrence.fastDay == null
              ? l10n.notificationHabitReminderTitle
              : l10n.notificationFastingTitle,
          body: occurrence.fastDay == null
              ? l10n.notificationHabitReminderBody(displayName)
              : _fastingBody(l10n, habit, occurrence.fastDay!),
          scheduledDate: occurrence.date,
          notificationDetails: details,
          androidScheduleMode: scheduleMode,
          matchDateTimeComponents: occurrence.repeat,
          payload: payload,
        );
        _log('Habit "$displayName" reminder scheduled for '
            '${occurrence.date} (repeat=${occurrence.repeat}, '
            'id=${_habitReminderId(habitId, occurrence.slot)})');
      } catch (e) {
        _log('Habit "$displayName" reminder schedule FAILED: $e');
      }
    }
  }

  /// A quarter of an hour after the congregation is due to start.
  static DateTime _timeAfterPrayer(Habit habit, DateTime date) =>
      _afterPrayerTime(habit.reminderAfterPrayer!, date);

  static DateTime _afterPrayerTime(int i, DateTime date) {
    final times = PrayerSettings.timesFor(date);
    final adhan = [
      times.fajr,
      times.dhuhr,
      times.asr,
      times.maghrib,
      times.isha,
    ][i];
    // Five minutes behind "did you pray?", so the two don't arrive together.
    return adhan.add(
        PrayerSettings.reminderDelay(i) + const Duration(minutes: 5));
  }

  /// Prayer times move daily, so these are single alarms for the coming days,
  /// renewed whenever the app is opened.
  @visibleForTesting
  static List<HabitReminderOccurrence> prayerReminderOccurrences(
    Habit habit,
    tz.TZDateTime now, {
    required DateTime Function(DateTime date) timeOn,
    required bool doneToday,
  }) {
    final result = <HabitReminderOccurrence>[];
    for (var day = doneToday ? 1 : 0;
        result.length < _kRepeatingReminderHorizon &&
            day < (habit.ramadanPlan != null ? 385 : 60);
        day++) {
      final date = DateTime(now.year, now.month, now.day + day);
      if (!habit.isHabitDay(date)) continue;
      final time = tz.TZDateTime.from(timeOn(date), tz.local);
      if (!time.isAfter(now)) continue;
      result.add(HabitReminderOccurrence(slot: result.length, date: time));
    }
    return result;
  }

  static String _fastingBody(
      AppLocalizations l10n, Habit habit, DateTime day) {
    final reason = switch (fastingReasons(day, habit.fastingOptions!).first) {
      FastingReason.whiteDay => l10n.fastWhiteDay,
      FastingReason.tasua => l10n.fastTasua,
      FastingReason.ashura => l10n.fastAshura,
      FastingReason.arafah => l10n.fastArafah,
      FastingReason.monday ||
      FastingReason.thursday =>
        DateFormat.EEEE(l10n.localeName).format(day),
    };
    // Suhoor ends at Fajr.
    final fajr =
        DateFormat.jm(l10n.localeName).format(PrayerSettings.timesFor(day).fajr);
    return l10n.notificationFastingBody(reason, fajr);
  }

  /// One alarm the evening before each coming fast.
  @visibleForTesting
  static List<HabitReminderOccurrence> fastingReminderOccurrences(
    Habit habit,
    tz.TZDateTime now, {
    required DateTime Function(DateTime eve) timeOn,
  }) {
    final result = <HabitReminderOccurrence>[];
    // Starting today: a reminder time after midnight can still be ahead.
    for (var day = 0;
        result.length < _kRepeatingReminderHorizon && day <= 90;
        day++) {
      final fast = DateTime(now.year, now.month, now.day + day);
      if (!habit.isHabitDay(fast)) continue;
      final eve = DateTime(fast.year, fast.month, fast.day - 1);
      final time = tz.TZDateTime.from(timeOn(eve), tz.local);
      if (!time.isAfter(now)) continue;
      result.add(HabitReminderOccurrence(
          slot: result.length, date: time, fastDay: fast));
    }
    return result;
  }

  static int _habitReminderId(int habitId, int slot) =>
      _kHabitReminderIdBase + habitId * _kHabitReminderIdStride + slot;

  // Builds the future reminder slots for one habit. Daily and weekday habits
  // repeat weekly on each of their days; interval habits expose their next
  // occurrences, because Android's local notifications can only repeat daily or
  // weekly, not every N days.
  //
  // With [doneToday], today's reminder is left out. A repeating alarm always
  // fires at the next matching time whatever date it is given, so today's
  // weekday becomes a single alarm a week out; the next reschedule makes it
  // repeat again.
  @visibleForTesting
  static List<HabitReminderOccurrence> habitReminderOccurrences(
    Habit habit,
    tz.TZDateTime now,
    int hour,
    int minute, {
    required bool doneToday,
  }) {
    bool isToday(DateTime d) =>
        d.year == now.year && d.month == now.month && d.day == now.day;

    if (habit.habitDays == HabitDays.REPEATING) {
      final interval = habit.habitPeriod?.first ?? 1;
      final period = interval > 0 ? interval : 1;
      final created = DateTime(
        habit.createdTime.year,
        habit.createdTime.month,
        habit.createdTime.day,
      );
      final today = DateTime(now.year, now.month, now.day);
      final elapsed = today.difference(created).inDays;
      var daysUntilNext = (period - (elapsed % period)) % period;
      var date = DateTime(today.year, today.month, today.day + daysUntilNext);
      var scheduled = tz.TZDateTime(
        tz.local,
        date.year,
        date.month,
        date.day,
        hour,
        minute,
      );
      if (daysUntilNext == 0 && (doneToday || !scheduled.isAfter(now))) {
        date = DateTime(date.year, date.month, date.day + period);
        scheduled = tz.TZDateTime(
          tz.local,
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        );
      }
      return <HabitReminderOccurrence>[
        for (var slot = 0; slot < _kRepeatingReminderHorizon; slot++)
          HabitReminderOccurrence(
            slot: slot,
            date: _datePlusDays(scheduled, date, slot * period, hour, minute),
          ),
      ];
    }

    // EVERYDAY and TIMES_PER_WEEK habits can be logged on any day. They use
    // one weekly slot per weekday rather than one daily alarm, so that a single
    // day can be skipped.
    final weekdays = habit.habitDays == HabitDays.DAYS_OF_WEEK
        ? ((habit.habitPeriod ?? const <int>[])
            .where((day) => day >= DateTime.monday && day <= DateTime.sunday)
            .toSet()
            .toList()
          ..sort())
        : List<int>.generate(7, (i) => i + 1);
    return <HabitReminderOccurrence>[
      for (var slot = 0; slot < weekdays.length; slot++)
        _weekly(slot, _nextWeekdayOccurrence(now, weekdays[slot], hour, minute),
            skip: doneToday, isToday: isToday),
    ];
  }

  static HabitReminderOccurrence _weekly(int slot, tz.TZDateTime next,
      {required bool skip, required bool Function(DateTime) isToday}) {
    if (skip && isToday(next)) {
      return HabitReminderOccurrence(
        slot: slot,
        date: tz.TZDateTime(tz.local, next.year, next.month, next.day + 7,
            next.hour, next.minute),
      );
    }
    return HabitReminderOccurrence(
      slot: slot,
      date: next,
      repeat: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  static tz.TZDateTime _datePlusDays(
    tz.TZDateTime base,
    DateTime baseDate,
    int days,
    int hour,
    int minute,
  ) {
    if (days == 0) return base;
    final date = DateTime(baseDate.year, baseDate.month, baseDate.day + days);
    return tz.TZDateTime(
        tz.local, date.year, date.month, date.day, hour, minute);
  }

  static tz.TZDateTime _nextWeekdayOccurrence(
    tz.TZDateTime now,
    int weekday,
    int hour,
    int minute,
  ) {
    final daysAhead = (weekday - now.weekday) % 7;
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day + daysAhead,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = tz.TZDateTime(
        tz.local,
        scheduled.year,
        scheduled.month,
        scheduled.day + 7,
        hour,
        minute,
      );
    }
    return scheduled;
  }

  static Future<void> cancelHabitReminder(int habitId) async {
    for (var slot = 0; slot < _kHabitReminderIdStride; slot++) {
      await _notificationsPlugin.cancel(id: _habitReminderId(habitId, slot));
    }
  }

  static Future<void> sendTestNotification() async {
    final l10n = await _currentLocalizations();
    await _notificationsPlugin.show(
      id: 99,
      title: l10n.notificationReminderTitle,
      body: l10n.notificationReminderBody(_localizedPrayerName(l10n, 0)),
      notificationDetails: _prayerReminderDetails(l10n),
      // A distinct payload (not a real prayer name) so _applyResponse
      // dismisses this like any other reminder but never writes to a
      // habit — this button is just for checking that notifications/
      // actions work, not a real "did you pray" prompt.
      payload: _kTestReminderPayload,
    );
  }

  // Plays the given voice directly through an in-app audio player, so
  // Settings can let the user preview a voice (honoring the current
  // Takbeer-only toggle) before saving it — without posting a system
  // notification, which would be pointless noise during a quick preview.
  static final AudioPlayer _testPlayer = AudioPlayer();

  static Future<void> playTestAdhan(AdhanVoiceOption voice) async {
    final takbeerOnly = PrayerSettings.adhanTakbeerOnly;
    final asset = takbeerOnly ? voice.takbeerAsset : voice.fullAsset;
    await _testPlayer.stop();
    await _testPlayer.play(AssetSource(asset.replaceFirst('assets/', '')));
  }

  static Future<void> stopTestAdhan() async {
    await _testPlayer.stop();
  }

  // Fires once the test playback finishes on its own (not via stopTestAdhan),
  // so the Settings screen can flip its button back to "play".
  static Stream<void> get onTestAdhanComplete => _testPlayer.onPlayerComplete;
}

@pragma('vm:entry-point')
void _handleBackgroundResponse(NotificationResponse response) {
  // This callback runs in a fresh background isolate that doesn't have the
  // Flutter plugin registrant set up automatically. Without this,
  // path_provider (used to locate demo.db) throws MissingPluginException and
  // the Yes/No answer is never written.
  _isBackgroundResponse = true;
  DartPluginRegistrant.ensureInitialized();
  _applyResponse(response);
}

void _handleResponse(NotificationResponse response) {
  if (response.notificationResponseType ==
      NotificationResponseType.selectedNotification) {
    NotificationService._openFromReminder(response.payload);
    return;
  }
  _applyResponse(response);
}

void _applyResponse(NotificationResponse response) async {
  final payload = response.payload;
  final actionId = response.actionId;
  _log('Notification response: actionId=$actionId, payload=$payload');
  if (payload == null) return;
  if (actionId == null || (actionId != 'yes' && actionId != 'no')) return;

  // The "Send a test reminder now" button in Settings reuses this same
  // Yes/No flow so the notification itself can be tested, but it isn't a
  // real "did you pray" prompt — it must not touch actual habit data.
  if (payload == _kTestReminderPayload) {
    _log('Test reminder response: dismissing without recording');
    if (response.id != null) {
      await _notificationsPlugin.cancel(id: response.id!);
    }
    return;
  }

  // Per-habit reminder responses use their own payload prefix and write to
  // the habit with that database id, rather than looking a prayer up by
  // name. Only YES_NO habits include the Yes/No actions.
  if (payload.startsWith(_kHabitReminderPayloadPrefix)) {
    final habitId =
        int.tryParse(payload.substring(_kHabitReminderPayloadPrefix.length));
    if (habitId == null) {
      _log('Invalid habit reminder payload: $payload');
      return;
    }
    if (_isBackgroundResponse) {
      final port = IsolateNameServer.lookupPortByName(_kHabitUpdatePortName);
      if (port != null) {
        port.send(<String, dynamic>{
          'type': 'habit',
          'habitId': habitId,
          'actionId': actionId,
        });
        _log('Forwarded $actionId for habit $habitId to UI isolate');
        if (response.id != null) {
          await _notificationsPlugin.cancel(id: response.id!);
        }
        return;
      }
    }
    final recorded = await _recordHabitReminderResponse(habitId, actionId);
    if (recorded && !_isBackgroundResponse) {
      NotificationService.habitDataRevision.value++;
    }
    if (response.id != null) {
      await _notificationsPlugin.cancel(id: response.id!);
    }
    return;
  }

  final prayerName = payload;

  // A background-isolate action can't safely write the Sembast database
  // while the UI isolate is alive: the UI isolate keeps its own in-memory
  // database instance, so the file would change underneath it and its
  // reload would still serve the old cached value. Hand the answer to the
  // UI isolate when it's listening; only write here when the app isn't
  // running (the next cold start then reads the file from scratch).
  if (_isBackgroundResponse) {
    final port = IsolateNameServer.lookupPortByName(_kHabitUpdatePortName);
    if (port != null) {
      port.send(<String, dynamic>{
        'type': 'prayer',
        'prayerName': prayerName,
        'actionId': actionId,
      });
      _log('Forwarded $actionId for "$prayerName" to UI isolate');
      if (response.id != null) {
        await _notificationsPlugin.cancel(id: response.id!);
      }
      return;
    }
  }

  final recorded = await _recordHabitResponse(prayerName, actionId);
  if (recorded && !_isBackgroundResponse) {
    NotificationService.habitDataRevision.value++;
  }

  // The action itself is already set to auto-dismiss (cancelNotification:
  // true), but cancel explicitly too as a safety net in case that platform
  // behavior is ever unavailable.
  if (response.id != null) {
    await _notificationsPlugin.cancel(id: response.id!);
  }
}

Future<bool> _recordHabitReminderResponse(int habitId, String actionId) async {
  final dao = HabitDao();
  final habits = await dao.getAll();
  Habit? habit;
  for (final h in habits) {
    if (h.id == habitId) {
      habit = h;
      break;
    }
  }
  if (habit == null) {
    _log('No habit with id $habitId found — response not recorded');
    return false;
  }
  habit.setHabitDataValue(DateTime.now(), actionId == 'yes' ? 1 : 0);
  await dao.updateHabit(habit);
  await NotificationService.pendingSync;
  _log('Recorded $actionId for habit "${habit.name}" '
      '(background=$_isBackgroundResponse)');
  return true;
}

Future<bool> _recordHabitResponse(String payload, String actionId) async {
  final (:prayer, :date) = NotificationService.parsePrayerPayload(payload);
  final prayerName = prayer;
  final dao = HabitDao();
  final habits = await dao.getAll();
  final habitName = '$prayerName Prayer';
  Habit? habit;
  for (final h in habits) {
    if (h.name == habitName) {
      habit = h;
      break;
    }
  }
  if (habit == null) {
    _log('No habit named "$habitName" found — response not recorded');
    return false;
  }
  habit.setHabitDataValue(date ?? DateTime.now(), actionId == 'yes' ? 1 : 0);
  // setHabitDataValue only mutates this in-memory Habit; without this it
  // was silently lost — nothing ever wrote the Yes/No answer back to the
  // database, so the habit's data never actually changed.
  await dao.updateHabit(habit);
  await NotificationService.pendingSync;
  _log('Recorded $actionId for "$habitName" '
      '(background=$_isBackgroundResponse)');
  return true;
}
