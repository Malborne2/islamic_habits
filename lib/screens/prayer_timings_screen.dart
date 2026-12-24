import 'package:flutter/material.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';
import 'package:islamic_habits/utility/responsive.dart';

/// Asked when a notification is switched on.
Future<void> askToNotify(BuildContext context) async {
  final granted = await NotificationService.requestPermission();
  if (!granted && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            AppLocalizations.of(context).notificationPermissionDenied)));
  }
  // Exact alarms too, so that reminders are on time from the start.
  await NotificationService.requestExactAlarmPermission();
}

/// Every time around the iqama in one place, in steps of five minutes. Changes
/// are saved as they are made.
class PrayerTimingsScreen extends StatefulWidget {
  const PrayerTimingsScreen({super.key});

  @override
  State<PrayerTimingsScreen> createState() => _PrayerTimingsScreenState();
}

class _PrayerTimingsScreenState extends State<PrayerTimingsScreen> {
  // Which of the two delays the five rows show.
  bool _asking = false;

  // The reminders are all timed from the iqama.
  Future<void> _reschedule() async {
    await NotificationService.schedulePrayerNotifications();
    await NotificationService.scheduleHabitReminders();
  }

  Future<void> _save(Future<void> saved) async {
    setState(() {});
    await saved;
    await _reschedule();
  }

  Future<void> _setAlert(bool on) async {
    if (on) await askToNotify(context);
    if (!mounted) return;
    await _save(PrayerSettings.setIqamaAlertEnabled(on));
  }

  Future<void> _setReminders(bool on) async {
    if (on) await askToNotify(context);
    if (!mounted) return;
    await _save(PrayerSettings.setRemindersEnabled(on));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final names = [
      l10n.prayerFajr,
      l10n.prayerDhuhr,
      l10n.prayerAsr,
      l10n.prayerMaghrib,
      l10n.prayerIsha,
    ];
    final delays = _asking
        ? PrayerSettings.reminderMinutes
        : PrayerSettings.iqamaMinutes;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerTimingsTitle)),
      body: ContentWidth(
        maxWidth: 560,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.iqamaAlertLabel),
              subtitle: Text(l10n.iqamaAlertSubtitle),
              value: PrayerSettings.iqamaAlertEnabled,
              onChanged: _setAlert,
            ),
            if (PrayerSettings.iqamaAlertEnabled)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _Stepper(
                  id: 'alert',
                  minutes: PrayerSettings.iqamaAlertMinutes,
                  min: 5,
                  max: 30,
                  onChanged: (minutes) =>
                      _save(PrayerSettings.setIqamaAlertMinutes(minutes)),
                ),
              ),
            const Divider(height: 24),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: false, label: Text(l10n.iqamaAfterAdhanTab)),
                ButtonSegment(value: true, label: Text(l10n.reminderAfterIqama)),
              ],
              selected: {_asking},
              onSelectionChanged: (selected) =>
                  setState(() => _asking = selected.single),
            ),
            const SizedBox(height: 8),
            // Asking is part of the prayer reminders, so it is switched here.
            if (_asking)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.prayerRemindersLabel),
                subtitle: Text(l10n.prayerRemindersSubtitle),
                value: PrayerSettings.remindersEnabled,
                onChanged: _setReminders,
              ),
            for (var i = 0; i < names.length; i++)
              Row(children: [
                Expanded(child: Text(names[i])),
                _Stepper(
                  id: '$i',
                  minutes: delays[i],
                  min: 0,
                  max: _asking ? 60 : 90,
                  onChanged: (minutes) => _save(_asking
                      ? PrayerSettings.setReminderMinutes(i, minutes)
                      : PrayerSettings.setIqamaMinutes(i, minutes)),
                ),
              ]),
          ],
        ),
      ),
    );
  }
}

/// Minutes between a minus and a plus. A value set before the steps were five
/// minutes moves to the next multiple.
class _Stepper extends StatelessWidget {
  final String id;
  final int minutes;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _Stepper({
    required this.id,
    required this.minutes,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final down = ((minutes - 1) ~/ 5 * 5).clamp(min, max);
    final up = ((minutes ~/ 5 + 1) * 5).clamp(min, max);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(
        key: ValueKey('minus-$id'),
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: minutes > min ? () => onChanged(down) : null,
      ),
      SizedBox(
        width: 80,
        child: Text(
          localizeDigits(context, l10n.reminderMinutesShort(minutes)),
          textAlign: TextAlign.center,
        ),
      ),
      IconButton(
        key: ValueKey('plus-$id'),
        icon: const Icon(Icons.add_circle_outline),
        onPressed: minutes < max ? () => onChanged(up) : null,
      ),
    ]);
  }
}
