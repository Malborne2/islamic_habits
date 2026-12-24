import 'package:flutter/material.dart';
import 'package:islamic_habits/utility/built_in_habits.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/utility/data_access_object.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/hijri_date.dart';
import 'package:islamic_habits/utility/hijri_names.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';
import 'package:islamic_habits/utility/ramadan.dart';
import 'package:islamic_habits/utility/responsive.dart';
import 'package:intl/intl.dart' show DateFormat;

class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key});
  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  List<Habit>? _habits;
  bool _reminders = true;

  @override
  void initState() {
    super.initState();
    NotificationService.habitDataRevision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    NotificationService.habitDataRevision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final habits = await HabitDao().getUnarchived();
    final reminders = await ramadanRemindersEnabled();
    if (!mounted) return;
    setState(() {
      _habits = habits;
      _reminders = reminders;
    });
  }

  Habit? _find(bool Function(Habit habit) test) {
    for (final habit in _habits ?? const <Habit>[]) {
      if (test(habit)) return habit;
    }
    return null;
  }

  Future<void> _change(Future<void> change) async {
    await change;
    await NotificationService.scheduleHabitReminders();
    // Reloads this screen, Home and the drawer.
    NotificationService.habitDataRevision.value++;
  }

  Future<void> _editGoal(int year, int pages) async {
    final l10n = AppLocalizations.of(context);
    var entered = '$pages';
    final goal = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.ramadanDailyGoal),
        content: TextFormField(
          initialValue: entered,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          onChanged: (value) => entered = value,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, int.tryParse(entered)),
            child: Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
          ),
        ],
      ),
    );
    if (goal == null || goal <= 0) return;
    await _change(setKhatmaGoal(year, goal.toDouble()));
  }

  Future<void> _setReminders(bool on) async {
    setState(() => _reminders = on);
    await setRamadanRemindersEnabled(on);
    await NotificationService.scheduleHabitReminders();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    String digits(String text) => localizeDigits(context, text);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final ramadan = ramadanFrom(today);
    final started = !ramadan.first.isAfter(today);
    // Whole days, whatever the clocks did in between.
    final apart = (ramadan.first.difference(today).inHours / 24).round().abs();
    final quran = _find((habit) => habit.name == kQuranName);
    final year = hijriOf(ramadan.first).hYear;
    final goal = quran?.ramadanGoalOn(ramadan.first);
    final read = quran == null
        ? 0
        : khatmaPagesRead(quran, ramadan.first, ramadan.days);
    final total =
        goal == null ? 0 : khatmasFor(goal, ramadan.days) * kQuranPages;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navRamadan)),
      body: _habits == null
          ? const SizedBox.shrink()
          : ContentWidth(
              maxWidth: 720,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 24),
                children: <Widget>[
                  Text(
                    started ? l10n.ramadanDay : l10n.ramadanDaysUntil,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    digits(started
                        ? '${apart + 1} / ${ramadan.days}'
                        : '$apart'),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.displayMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (!started)
                    Text(
                      digits('${formatHijri(hijriOf(ramadan.first), 'd MMMM yyyy', locale)}'
                          '\n${DateFormat.yMMMMEEEEd(locale).format(ramadan.first)}'),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: Text(l10n.habitTaraweeh),
                    subtitle: Text(l10n.ramadanTaraweehHint),
                    value: _find((h) => h.ramadanPlan == kPlanTaraweeh) != null,
                    onChanged: (on) => _change(setTaraweeh(on)),
                  ),
                  SwitchListTile(
                    title: Text(l10n.ramadanKhatma),
                    subtitle: Text(l10n.ramadanKhatmaHint),
                    value: goal != null,
                    onChanged: (on) => _change(setKhatmaGoal(year,
                        on ? pagesPerDay(ramadan.days).toDouble() : 0)),
                  ),
                  if (goal != null)
                    ListTile(
                      title: Text(l10n.ramadanDailyGoal),
                      subtitle: Text(digits(
                          l10n.ramadanPagesPerDay(goal.round()))),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editGoal(year, goal.round()),
                    ),
                  // Pages can only be counted while the habit counts pages.
                  if (started && goal != null && quran!.numberUnit == 'pages')
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          LinearProgressIndicator(
                              value: (read / total).clamp(0, 1),
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(5)),
                          const SizedBox(height: 8),
                          Text(digits(
                              l10n.ramadanPagesRead(read, total))),
                          // What is left, over today and the days after it.
                          if (read < total)
                            Text(digits(l10n.ramadanPagesToFinish(
                                pagesPerDay(
                                    ramadan.days - apart, read, total)))),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(l10n.ramadanPlanHint,
                        style: theme.textTheme.bodySmall),
                  ),
                  const Divider(height: 32),
                  SwitchListTile(
                    title: Text(l10n.ramadanReminders),
                    subtitle: Text(l10n.ramadanRemindersHint),
                    value: _reminders,
                    onChanged: _setReminders,
                  ),
                ],
              ),
            ),
    );
  }
}
