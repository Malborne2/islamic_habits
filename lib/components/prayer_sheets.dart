import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';

// The iqama time and the two notifications around it. Changes are saved as
// they are made, in steps of five minutes.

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

// The reminders are all timed from the iqama.
Future<void> _reschedule() async {
  await NotificationService.schedulePrayerNotifications();
  await NotificationService.scheduleHabitReminders();
}

List<String> _prayerNames(AppLocalizations l10n) => [
      l10n.prayerFajr,
      l10n.prayerDhuhr,
      l10n.prayerAsr,
      l10n.prayerMaghrib,
      l10n.prayerIsha,
    ];

Future<void> _showSheet(BuildContext context, String title,
        List<Widget> Function(BuildContext, StateSetter) children) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ...children(context, setState),
              ],
            ),
          ),
        ),
      ),
    );

Future<void> _save(StateSetter setState, Future<void> saved) async {
  setState(() {});
  await saved;
  await _reschedule();
}

/// The iqama time of one prayer, opened from the prayer times screen.
Future<void> showIqamaSheet(BuildContext context, int prayer) {
  final l10n = AppLocalizations.of(context);
  return _showSheet(
    context,
    _prayerNames(l10n)[prayer],
    (context, setState) => [
      _StepperRow(
        label: l10n.iqamaAfterAdhanTab,
        id: 'iqama',
        minutes: PrayerSettings.iqamaMinutes[prayer],
        max: 90,
        onChanged: (minutes) => _save(
            setState, PrayerSettings.setIqamaMinutes(prayer, minutes)),
      ),
    ],
  );
}

/// All five iqama times, for those who look for them in Settings.
Future<void> _showAllIqamaSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final names = _prayerNames(l10n);
  return _showSheet(
    context,
    l10n.iqamaTimesLabel,
    (context, setState) => [
      Text(l10n.iqamaAfterAdhanTab),
      const SizedBox(height: 8),
      for (var i = 0; i < 5; i++)
        _StepperRow(
          label: names[i],
          id: 'iqama-$i',
          minutes: PrayerSettings.iqamaMinutes[i],
          max: 90,
          onChanged: (minutes) =>
              _save(setState, PrayerSettings.setIqamaMinutes(i, minutes)),
        ),
    ],
  );
}

/// The row in Prayer time settings, showing the current minutes.
class IqamaTimesRow extends StatefulWidget {
  const IqamaTimesRow({super.key});

  @override
  State<IqamaTimesRow> createState() => _IqamaTimesRowState();
}

class _IqamaTimesRowState extends State<IqamaTimesRow> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.iqamaTimesLabel),
      subtitle: Text(localizeDigits(
          context, PrayerSettings.iqamaMinutes.join(' · '))),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        await _showAllIqamaSheet(context);
        if (mounted) setState(() {});
      },
    );
  }
}

String _soundLabel(AppLocalizations l10n, IqamaAlertSound sound) =>
    switch (sound) {
      IqamaAlertSound.sound => l10n.iqamaSoundOption,
      IqamaAlertSound.vibrate => l10n.iqamaVibrateOption,
      IqamaAlertSound.silent => l10n.iqamaSilentOption,
    };

Future<void> _showBeforeIqamaSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return _showSheet(
    context,
    l10n.iqamaAlertLabel,
    (context, setState) => [
      _StepperRow(
        label: l10n.iqamaAlertLabel,
        id: 'alert',
        minutes: PrayerSettings.iqamaAlertMinutes,
        min: 5,
        max: 30,
        onChanged: (minutes) => _save(
            setState, PrayerSettings.setIqamaAlertMinutes(minutes)),
      ),
      const SizedBox(height: 8),
      SegmentedButton<IqamaAlertSound>(
        showSelectedIcon: false,
        segments: [
          for (final sound in IqamaAlertSound.values)
            ButtonSegment(value: sound, label: Text(_soundLabel(l10n, sound))),
        ],
        selected: {PrayerSettings.iqamaAlertSound},
        onSelectionChanged: (selected) => _save(
            setState, PrayerSettings.setIqamaAlertSound(selected.single)),
      ),
    ],
  );
}

/// Whether one number can stand for all five delays: they are the same, or
/// untouched (where only Maghrib is sooner).
bool _delaysAreSimple() =>
    PrayerSettings.reminderMinutes.toSet().length == 1 ||
    listEquals(PrayerSettings.reminderMinutes,
        PrayerSettings.kDefaultReminderMinutes);

Future<void> _showAskSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final names = _prayerNames(l10n);
  var perPrayer = !_delaysAreSimple();
  Future<void> setAll(StateSetter setState, int minutes) async {
    final saved = [
      for (var i = 0; i < 5; i++) PrayerSettings.setReminderMinutes(i, minutes)
    ];
    await _save(setState, Future.wait(saved));
  }

  return _showSheet(
    context,
    l10n.askPrayedLabel,
    (context, setState) {
      final delays = PrayerSettings.reminderMinutes;
      return [
        Text(l10n.prayerRemindersSubtitle),
        const SizedBox(height: 8),
        if (!perPrayer) ...[
          _StepperRow(
            label: l10n.reminderAfterIqama,
            id: 'ask',
            minutes: delays[0],
            max: 60,
            onChanged: (minutes) => setAll(setState, minutes),
          ),
          if (delays[3] != delays[0])
            Text(
              '${names[3]}: ${localizeDigits(context, l10n.reminderMinutesShort(delays[3]))}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.differentPerPrayer),
          value: perPrayer,
          onChanged: (on) {
            perPrayer = on;
            if (on) {
              setState(() {});
            } else {
              setAll(setState, delays[0]);
            }
          },
        ),
        if (perPrayer)
          for (var i = 0; i < 5; i++)
            _StepperRow(
              label: names[i],
              id: '$i',
              minutes: delays[i],
              max: 60,
              onChanged: (minutes) => _save(
                  setState, PrayerSettings.setReminderMinutes(i, minutes)),
            ),
      ];
    },
  );
}

/// The two notifications, each a switch with good defaults. Tapping the row
/// opens its details.
class PrayerNotificationRows extends StatefulWidget {
  /// Called after a switch changes, so the screen can re-check permissions.
  final VoidCallback? onChanged;

  const PrayerNotificationRows({super.key, this.onChanged});

  @override
  State<PrayerNotificationRows> createState() => _PrayerNotificationRowsState();
}

class _PrayerNotificationRowsState extends State<PrayerNotificationRows> {
  Future<void> _switch(bool on, Future<void> Function(bool) save) async {
    if (on) await askToNotify(context);
    if (!mounted) return;
    final saved = save(on);
    setState(() {});
    await saved;
    widget.onChanged?.call();
    await _reschedule();
  }

  Future<void> _open(Future<void> Function(BuildContext) sheet) async {
    await sheet(context);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final delays = PrayerSettings.reminderMinutes;
    final low = delays.reduce((a, b) => a < b ? a : b);
    final high = delays.reduce((a, b) => a > b ? a : b);
    final before = '${l10n.reminderMinutesShort(PrayerSettings.iqamaAlertMinutes)}'
        ' · ${_soundLabel(l10n, PrayerSettings.iqamaAlertSound)}';
    final ask =
        l10n.minutesAfterIqama(low == high ? '$low' : '$low–$high');
    Widget row(String id, String title, String summary, bool value,
            Future<void> Function(bool) save,
            Future<void> Function(BuildContext) sheet) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          subtitle: Text(localizeDigits(context, summary)),
          onTap: () => _open(sheet),
          trailing: Switch(
            key: ValueKey('switch-$id'),
            value: value,
            onChanged: (on) => _switch(on, save),
          ),
        );

    return Column(children: [
      row(
          'before',
          l10n.iqamaAlertLabel,
          before,
          PrayerSettings.iqamaAlertEnabled,
          PrayerSettings.setIqamaAlertEnabled,
          _showBeforeIqamaSheet),
      row(
          'ask',
          l10n.askPrayedLabel,
          ask,
          PrayerSettings.remindersEnabled,
          PrayerSettings.setRemindersEnabled,
          _showAskSheet),
    ]);
  }
}

/// A label, then minutes between a minus and a plus. A value set before the
/// steps were five minutes moves to the next multiple.
class _StepperRow extends StatelessWidget {
  final String label;
  final String id;
  final int minutes;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _StepperRow({
    required this.label,
    required this.id,
    required this.minutes,
    this.min = 0,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final down = ((minutes - 1) ~/ 5 * 5).clamp(min, max);
    final up = ((minutes ~/ 5 + 1) * 5).clamp(min, max);
    return Row(children: [
      Expanded(child: Text(label)),
      IconButton(
        key: ValueKey('minus-$id'),
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: minutes > min ? () => onChanged(down) : null,
      ),
      SizedBox(
        width: 72,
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
