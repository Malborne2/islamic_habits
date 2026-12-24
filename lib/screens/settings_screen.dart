import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/screens/backup_screen.dart';
import 'package:islamic_habits/screens/prayer_settings_screen.dart';
import 'package:islamic_habits/utility/bloc/bloc.dart';
import 'package:islamic_habits/utility/constants.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/hijri_date.dart';
import 'package:islamic_habits/utility/hijri_names.dart';
import 'package:islamic_habits/utility/language_settings.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';
import 'package:islamic_habits/utility/responsive.dart';
import 'package:islamic_habits/utility/shared_prefrences_helper.dart';
import 'package:islamic_habits/utility/widget_service.dart';
import 'package:islamic_habits/utility/widget_settings.dart';

// weekday is an ISO weekday int (1=Monday .. 7=Sunday).
String _weekdayName(AppLocalizations l10n, int weekday) {
  switch (weekday) {
    case 1:
      return l10n.weekdayMonday;
    case 2:
      return l10n.weekdayTuesday;
    case 3:
      return l10n.weekdayWednesday;
    case 4:
      return l10n.weekdayThursday;
    case 5:
      return l10n.weekdayFriday;
    case 6:
      return l10n.weekdaySaturday;
    default:
      return l10n.weekdaySunday;
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _startOfWeek = kStartOfWeek;

  @override
  void initState() {
    super.initState();
    // The widget's own configure screen may have changed it since startup.
    WidgetSettings.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _onHijriOffsetChanged(int? days) async {
    if (days == null) return;
    await saveHijriOffset(days);
    if (!mounted) return;
    setState(() {});
    // The fasting days move with the date.
    NotificationService.habitDataRevision.value++;
    WidgetService.update(context);
    await NotificationService.scheduleHabitReminders();
  }

  Future<void> _onStartOfWeekChanged(int? weekday) async {
    if (weekday == null) return;
    setState(() => _startOfWeek = weekday);
    kStartOfWeek = weekday;
    Habit.startOfWeek = weekday;
    await SharedPreferencesHelper.setStartOfWeek(weekday);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeMode = context.watch<ThemeBloc>().state.mode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ContentWidth(
        maxWidth: 720,
        child: ListView(
          children: <Widget>[
            ListTile(
              title: Text(l10n.settingsTheme),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                        value: ThemeMode.system, label: Text(l10n.themeSystem)),
                    ButtonSegment(
                        value: ThemeMode.light, label: Text(l10n.themeLight)),
                    ButtonSegment(
                        value: ThemeMode.dark, label: Text(l10n.themeDark)),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (modes) => context
                      .read<ThemeBloc>()
                      .add(ThemeChanged(mode: modes.first)),
                ),
              ),
            ),
            ListTile(
              title: Text(l10n.settingsStartOfWeek),
              trailing: DropdownButton<int>(
                value: _startOfWeek,
                items: List.generate(
                  7,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text(_weekdayName(l10n, i + 1)),
                  ),
                ),
                onChanged: _onStartOfWeekChanged,
              ),
            ),
            ListTile(
              title: Text(l10n.settingsHijriAdjustment),
              subtitle: Text(localizeDigits(
                  context,
                  formatHijri(hijriOf(DateTime.now()), 'd MMMM yyyy',
                      Localizations.localeOf(context).toString()))),
              trailing: DropdownButton<int>(
                value: kHijriOffset,
                items: [
                  for (var days = -2; days <= 2; days++)
                    DropdownMenuItem(
                      value: days,
                      child: Text(
                          localizeDigits(
                              context, days > 0 ? '+$days' : '$days'),
                          textDirection: TextDirection.ltr),
                    ),
                ],
                onChanged: _onHijriOffsetChanged,
              ),
            ),
            ListTile(
              title: Text(l10n.settingsLanguage),
              trailing: DropdownButton<String>(
                value: LanguageSettings.locale?.languageCode ?? 'system',
                items: [
                  DropdownMenuItem(
                      value: 'system',
                      child: Text(l10n.settingsLanguageSystem)),
                  ...kSupportedLocales.map((locale) => DropdownMenuItem(
                        value: locale.languageCode,
                        child: Text(kLanguageNames[locale.languageCode]!),
                      )),
                ],
                onChanged: (value) {
                  setState(() {
                    LanguageSettings.setLocale(
                        value == null || value == 'system'
                            ? null
                            : Locale(value));
                  });
                  WidgetsBinding.instance.addPostFrameCallback((_) async {
                    WidgetService.update(context);
                    // Channel names and pending notifications carry text.
                    await NotificationService.createChannels();
                    await NotificationService.schedulePrayerNotifications();
                    await NotificationService.scheduleHabitReminders();
                  });
                },
              ),
            ),
            if (Localizations.localeOf(context).languageCode == 'ar')
              ListTile(
                title: Text(l10n.settingsNumerals),
                trailing: DropdownButton<bool>(
                  value: NumeralSettings.useEasternArabicNumerals,
                  items: [
                    DropdownMenuItem(
                        value: false, child: Text(l10n.numeralsWestern)),
                    DropdownMenuItem(
                        value: true, child: Text(l10n.numeralsEastern)),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      NumeralSettings.setUseEasternArabicNumerals(value);
                    });
                  },
                ),
              ),
            const Divider(),
            ListTile(
              title: Text(l10n.settingsWidgetTransparency),
              subtitle: Slider(
                value: WidgetSettings.backgroundAlpha.toDouble(),
                min: 0,
                max: 255,
                divisions: 17,
                label: localizeDigits(context,
                    '${(WidgetSettings.backgroundAlpha / 255 * 100).round()}%'),
                onChanged: (value) {
                  setState(() {
                    WidgetSettings.backgroundAlpha = value.round();
                  });
                  WidgetSettings.setBackgroundAlpha(value.round());
                  WidgetService.update(context);
                },
              ),
            ),
            const Divider(),
            ListTile(
              title: Text(l10n.settingsPrayerTimeSettings),
              subtitle: Text(l10n.settingsPrayerTimeSettingsSubtitle),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PrayerSettingsScreen(),
                        settings: const RouteSettings(
                            name: '/PrayerSettingsScreen')));
              },
            ),
            const Divider(),
            ListTile(
              title: Text(l10n.settingsBackupRestore),
              subtitle: Text(l10n.settingsBackupRestoreSubtitle),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const BackupScreen(),
                        settings: const RouteSettings(name: '/BackupScreen')));
              },
            ),
          ],
        ),
      ),
    );
  }
}
