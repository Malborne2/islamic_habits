import 'dart:async';

import 'package:islamic_habits/utility/hijri_names.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:islamic_habits/utility/hijri_date.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:islamic_habits/components/habit_drawer.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/utility/functions.dart' show addDays;
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';
import 'package:islamic_habits/utility/prayer_moment.dart';
import 'package:islamic_habits/utility/prayer_settings.dart';
import 'package:islamic_habits/utility/responsive.dart';
import 'package:islamic_habits/utility/route_observer.dart';
import 'package:islamic_habits/utility/world_cities.dart';

class PrayersScreen extends StatefulWidget {
  final List<Habit> habits;
  const PrayersScreen({super.key, required this.habits});
  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> with RouteAware {
  /// Text and spacing relative to a tall phone, set from the height the
  /// screen actually has so the whole day fits without scrolling.
  double _scale = 1;

  DateTime _selectedDate = DateTime.now();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker =
        Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  // Shows changes made in Settings as soon as the user comes back.
  @override
  void didPopNext() => setState(() {});

  void _showDay(DateTime date) => setState(() => _selectedDate = date);

  String _time(DateTime time) => localizeDigits(context,
      DateFormat.jm(Localizations.localeOf(context).toString()).format(time));

  String _countdown(Duration left) {
    // Rounded up, so it reaches zero at the time itself.
    final total = (left.inMilliseconds / 1000).ceil();
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = total ~/ 3600;
    final clock = '${two(total % 3600 ~/ 60)}:${two(total % 60)}';
    return localizeDigits(context, hours > 0 ? '$hours:$clock' : clock);
  }

  List<String> _names(AppLocalizations l10n) => [
        l10n.prayerFajr,
        l10n.prayerDhuhr,
        l10n.prayerAsr,
        l10n.prayerMaghrib,
        l10n.prayerIsha,
      ];

  IconData _iconForMode(PrayerNotifyMode mode) => switch (mode) {
        PrayerNotifyMode.notify => Icons.notifications_active,
        PrayerNotifyMode.silent => Icons.notifications_off_outlined,
        PrayerNotifyMode.adhan => Icons.volume_up,
      };

  String _labelForMode(AppLocalizations l10n, PrayerNotifyMode mode) =>
      switch (mode) {
        PrayerNotifyMode.notify => l10n.notifyMode,
        PrayerNotifyMode.silent => l10n.silentMode,
        PrayerNotifyMode.adhan => l10n.adhanMode,
      };

  Future<void> _cyclePrayerMode(int index) async {
    const order = [
      PrayerNotifyMode.notify,
      PrayerNotifyMode.silent,
      PrayerNotifyMode.adhan,
    ];
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final current = PrayerSettings.prayerModes[index];
    final next = order[(order.indexOf(current) + 1) % order.length];
    final saved = PrayerSettings.setPrayerMode(index, next);
    setState(() {});
    // Names the new mode, since the three icons alone are easy to misread.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        content: Text('${_names(l10n)[index]}: ${_labelForMode(l10n, next)}'),
      ));
    await saved;
    await NotificationService.schedulePrayerNotifications();
  }

  Future<void> _editIqama(int index) async {
    final l10n = AppLocalizations.of(context);
    var minutes = PrayerSettings.iqamaMinutes[index];
    final result = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('${l10n.iqamaLabel} · ${_names(l10n)[index]}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.iqamaMinutesTitle, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: minutes > 0
                        ? () => setDialogState(() => minutes--)
                        : null,
                  ),
                  SizedBox(
                    width: 72,
                    child: Text(
                      localizeDigits(context, '$minutes'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: minutes < 90
                        ? () => setDialogState(() => minutes++)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, minutes),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    await PrayerSettings.setIqamaMinutes(index, result);
    if (mounted) setState(() {});
    // The reminders are timed from the iqama.
    await NotificationService.schedulePrayerNotifications();
    await NotificationService.scheduleHabitReminders();
  }

  Widget _header(AppLocalizations l10n, PrayerMoment moment, DateTime now) {
    final theme = Theme.of(context);
    final city = cityAt(PrayerSettings.latitude, PrayerSettings.longitude);
    final cityName = city == null
        ? PrayerSettings.cityName
        : localizedCityName(context, city);
    final label =
        moment.awaitingIqama ? l10n.iqamaInLabel : l10n.nextPrayerLabel;
    return Column(
      children: [
        Text('$label · ${_names(l10n)[moment.prayer]}',
            textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        Text(
          _countdown(moment.target.difference(now)),
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 56 * _scale,
            fontWeight: FontWeight.w300,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (cityName.isNotEmpty)
          Text(cityName,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall),
      ],
    );
  }

  Widget _dateBar(AppLocalizations l10n, DateTime now) {
    final locale = Localizations.localeOf(context).toString();
    final isToday = DateUtils.isSameDay(_selectedDate, now);
    HijriCalendar.setLocal(locale == 'ar' ? 'ar' : 'en');
    final hijri = formatHijri(
        hijriOf(_selectedDate), 'dd MMMM yyyy', locale);
    final gregorian = localizeDigits(
        context,
        isToday
            ? '${l10n.todayLabel} · ${DateFormat.MMMd(locale).format(_selectedDate)}'
            : DateFormat.yMMMEd(locale).format(_selectedDate));

    return Row(
      children: [
        // The chevrons mirror themselves in right-to-left languages.
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => _showDay(addDays(_selectedDate, -1)),
        ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showDay(DateTime.now()),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Text(localizeDigits(context, hijri),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  Text(localizeDigits(context, gregorian),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () => _showDay(addDays(_selectedDate, 1)),
        ),
      ],
    );
  }

  Widget _prayerRow(AppLocalizations l10n, int index, DateTime adhan,
      {required bool highlighted, required bool passed}) {
    final theme = Theme.of(context);
    final offset = PrayerSettings.iqamaMinutes[index];
    final iqama = adhan.add(Duration(minutes: offset));
    final mode = PrayerSettings.prayerModes[index];
    // Prayers already called today step back.
    final color = passed ? theme.disabledColor : theme.colorScheme.onSurface;

    return Card(
      margin: EdgeInsets.symmetric(vertical: 3 * _scale),
      // Flat on the page's own background: only an outline, brighter for the
      // next prayer.
      color: theme.scaffoldBackgroundColor,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.onSurface
              .withValues(alpha: highlighted ? 1 : 0.14),
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(16, 4 * _scale, 4, 4 * _scale),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(_names(l10n)[index],
                        softWrap: false,
                        style: TextStyle(
                            fontSize: 22 * _scale,
                            fontWeight: FontWeight.w500,
                            color: color)),
                  ),
                  InkWell(
                    onTap: () => _editIqama(index),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 2 * _scale),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${l10n.iqamaLabel} ${_time(iqama)} '
                          '(${localizeDigits(context, '+$offset')})',
                          softWrap: false,
                          style: TextStyle(
                              fontSize: 15 * _scale,
                              color: passed
                                  ? theme.disabledColor
                                  : theme.textTheme.bodySmall?.color),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Shrinks on narrow screens instead of running off the card.
            ConstrainedBox(
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _time(adhan),
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 30 * _scale,
                    fontWeight: FontWeight.w600,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(_iconForMode(mode), size: 22),
              tooltip: _labelForMode(l10n, mode),
              onPressed: () => _cyclePrayerMode(index),
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sunriseRow(AppLocalizations l10n, DateTime sunrise) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      // Lines up with the prayer names and adhan times in the cards.
      padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 56, 6) *
          _scale.clamp(0.0, 1.0),
      child: Row(
        children: [
          Expanded(child: Text(l10n.prayerSunrise, style: style)),
          Text(_time(sunrise), style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final moment = prayerMoment(now, PrayerSettings.timesFor(now),
        PrayerSettings.timesFor(addDays(now, 1)), PrayerSettings.iqamaMinutes);
    final shown = PrayerSettings.timesFor(_selectedDate);
    final adhans = fivePrayers(shown);
    final isToday = DateUtils.isSameDay(_selectedDate, now);
    final highlightHere = DateUtils.isSameDay(_selectedDate, moment.adhan);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPrayerTimes)),
      drawer: HabitDrawer(habits: widget.habits),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 760,
          // The rows share whatever height is left. On screens too short for
          // that, the page scrolls instead.
          child: LayoutBuilder(
            builder: (context, constraints) {
              _scale = (constraints.maxHeight / 840).clamp(0.68, 1.2);
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(l10n, moment, now),
                          const SizedBox(height: 8),
                          _dateBar(l10n, now),
                          const SizedBox(height: 8),
                          for (var i = 0; i < 5; i++) ...[
                            Expanded(
                              child: _prayerRow(
                                l10n,
                                i,
                                adhans[i],
                                highlighted:
                                    highlightHere && moment.prayer == i,
                                passed: isToday &&
                                    adhans[i].isBefore(now) &&
                                    !(highlightHere && moment.prayer == i),
                              ),
                            ),
                            if (i == 0) _sunriseRow(l10n, shown.sunrise),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
