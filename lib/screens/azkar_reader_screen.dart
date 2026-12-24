import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:islamic_habits/components/paper.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/screens/azkar_screen.dart';
import 'package:islamic_habits/screens/tasbeeh_screen.dart';
import 'package:islamic_habits/utility/azkar.dart';
import 'package:islamic_habits/utility/azkar_habits.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/notification_service.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';

/// Reads one set, a supplication to a page. Each tap counts one repetition and
/// the page turns by itself after the last; counts last until the day ends.
class AzkarReaderScreen extends StatefulWidget {
  final AzkarChapter chapter;
  final List<Habit> habits;

  const AzkarReaderScreen(
      {super.key, required this.chapter, required this.habits});

  @override
  State<AzkarReaderScreen> createState() => _AzkarReaderScreenState();
}

class _AzkarReaderScreenState extends State<AzkarReaderScreen> {
  static const _turn = Duration(milliseconds: 350);

  PageController? _pages;
  late List<int> _counts;
  int _page = 0;
  bool _canAddHabit = false;

  List<Dhikr> get _items => widget.chapter.items;
  late final List<List<int>> _steps = azkarSteps(_items);

  bool _isDone(int item) => _counts[item] >= _items[item].count;

  /// The item being counted on a page: its first unfinished one.
  int _current(int page) => _steps[page]
      .firstWhere((i) => !_isDone(i), orElse: () => _steps[page].last);

  @override
  void initState() {
    super.initState();
    final set = widget.chapter.id;
    if (kAzkarHabits.containsKey(set)) {
      hasAzkarHabit(set).then((has) {
        if (mounted && !has) setState(() => _canAddHabit = true);
      });
    }
    AzkarStore.counts(widget.chapter, DateTime.now()).then((counts) {
      if (!mounted) return;
      _counts = counts;
      // The after-prayer set is said after every prayer, so a finished one
      // starts over.
      if (widget.chapter.id == 'afterPrayer' && _finished) {
        _counts.fillRange(0, _counts.length, 0);
      }
      // Carry on from the first page still unfinished.
      var first = 0;
      while (first < _steps.length - 1 && _steps[first].every(_isDone)) {
        first++;
      }
      setState(() {
        _page = first;
        _pages = PageController(initialPage: first);
      });
    });
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _save() =>
      AzkarStore.saveCounts(widget.chapter, _counts, DateTime.now());

  void _go(int page) =>
      _pages!.animateToPage(page, duration: _turn, curve: Curves.easeInOut);

  Future<void> _count() async {
    final page = _page;
    final item = _current(page);
    if (_isDone(item)) return;
    setState(() => _counts[item]++);
    _save();
    if (!_isDone(item)) {
      HapticFeedback.selectionClick();
      return;
    }
    HapticFeedback.mediumImpact();
    if (_steps[page].every(_isDone)) await _finishPage(page);
  }

  Future<void> _finishPage(int page) async {
    if (_finished) {
      await completeAzkarHabit(widget.chapter.id, widget.habits);
    }
    // A moment to see the ring close before the page turns.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mounted && _page == page && page + 1 < _steps.length) _go(page + 1);
  }

  Future<void> _useBeads(int page) async {
    final step = _steps[page];
    final counts = [for (final i in step) _items[i].count];
    var said = step.fold(0, (sum, i) => sum + _counts[i]);
    // Coming back to a finished tasbih starts it again.
    if (said >= counts.fold(0, (sum, count) => sum + count)) said = 0;
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
        builder: (_) => TasbeehScreen(
            habits: widget.habits,
            tasbih: TasbihRun(
                title: azkarTitle(context, widget.chapter),
                counts: counts,
                said: said,
                phrase: _items[step.first].beads))));
    if (result == null || !mounted) return;
    setState(() => spreadCount(_counts, step, _items, result));
    _save();
    if (step.every(_isDone)) await _finishPage(page);
  }

  bool get _finished => List.generate(_items.length, _isDone).every((d) => d);

  Future<void> _addHabit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _canAddHabit = false);
    widget.habits.addAll(await useAzkarHabit(widget.chapter.id));
    if (_pages != null && _finished) {
      await completeAzkarHabit(widget.chapter.id, widget.habits);
    }
    NotificationService.habitDataRevision.value++;
    await NotificationService.scheduleHabitReminders();
    messenger.showSnackBar(SnackBar(content: Text(l10n.azkarHabitAdded)));
  }

  void _reset() {
    setState(() => _counts.fillRange(0, _counts.length, 0));
    _save();
    _go(0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PaperColors.of(context);
    final pages = _pages;

    return Scaffold(
      backgroundColor: colors.desk,
      appBar: PaperAppBar(
        title: azkarTitle(context, widget.chapter),
        actions: [
          if (_canAddHabit)
            IconButton(
              tooltip: l10n.azkarAddHabit,
              icon: const Icon(Icons.add_task),
              onPressed: _addHabit,
            ),
          IconButton(
            tooltip: l10n.azkarReset,
            icon: const Icon(Icons.refresh),
            onPressed: pages == null ? null : _reset,
          ),
        ],
      ),
      body: pages == null
          ? const SizedBox.shrink()
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: pages,
                      itemCount: _steps.length,
                      onPageChanged: (page) => setState(() => _page = page),
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                        child: GestureDetector(
                          onTap: _count,
                          child: ScrollSheet(
                            child: _steps[index].length == 1
                                ? _DhikrPage(
                                    _items[_steps[index].single],
                                    onBeads:
                                        _items[_steps[index].single].beads ==
                                                null
                                            ? null
                                            : () => _useBeads(index),
                                  )
                                : _TasbihPage(
                                    items: [
                                      for (final i in _steps[index]) _items[i]
                                    ],
                                    counts: [
                                      for (final i in _steps[index]) _counts[i]
                                    ],
                                    onBeads: () => _useBeads(index),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _CounterBar(
                    said: _counts[_current(_page)],
                    times: _items[_current(_page)].count,
                    page: _page,
                    pages: _steps.length,
                    onCount: _count,
                    onPrevious: _page > 0 ? () => _go(_page - 1) : null,
                    onNext:
                        _page + 1 < _steps.length ? () => _go(_page + 1) : null,
                  ),
                ],
              ),
            ),
    );
  }
}

class _DhikrPage extends StatelessWidget {
  final Dhikr dhikr;

  final VoidCallback? onBeads;

  const _DhikrPage(this.dhikr, {this.onBeads});

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final transliteration = dhikr.transliteration(language);
    final translation = dhikr.translation(language);
    final notes = [dhikr.virtue(language), dhikr.source(language)].nonNulls;

    // Short texts sit in the middle of the page; long ones scroll.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                localizeDigits(context, dhikr.arabic),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.ink, fontSize: 25, height: 2),
              ),
              if (transliteration != null) ...[
                const SizedBox(height: 16),
                Text(transliteration,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: colors.faded,
                        fontSize: 16,
                        fontStyle: FontStyle.italic)),
              ],
              if (translation != null) ...[
                const SizedBox(height: 16),
                Text(translation,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.ink, fontSize: 16)),
              ],
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 20),
                Center(
                    child: CustomPaint(
                        size: const Size(14, 14),
                        painter: _Flourish(colors.gold))),
                for (final note in notes) ...[
                  const SizedBox(height: 10),
                  Text(localizeDigits(context, note),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: colors.faded, fontSize: 13, height: 1.6)),
                ],
              ],
              if (onBeads != null) ...[
                const SizedBox(height: 20),
                Center(child: _BeadsButton(onBeads!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The tasbih phrases together, counted here by tapping or on the beads.
class _TasbihPage extends StatelessWidget {
  final List<Dhikr> items;
  final List<int> counts;
  final VoidCallback onBeads;

  const _TasbihPage(
      {required this.items, required this.counts, required this.onBeads});

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final language = Localizations.localeOf(context).languageCode;
    var current = 0;
    while (current < items.length - 1 && counts[current] >= items[current].count) {
      current++;
    }

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                Text(
                  items[i].arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: i == current ? colors.ink : colors.faded,
                      fontSize: 25,
                      height: 2),
                ),
                if (items[i].transliteration(language) case final spelled?)
                  Text(spelled,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: colors.faded,
                          fontSize: 14,
                          fontStyle: FontStyle.italic)),
                if (items[i].translation(language) case final meaning?)
                  Text(meaning,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.faded, fontSize: 14)),
                Text(
                  localizeDigits(context, '${counts[i]} / ${items[i].count}'),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.faded, fontSize: 14),
                ),
                const SizedBox(height: 20),
              ],
              Center(child: _BeadsButton(onBeads)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BeadsButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _BeadsButton(this.onPressed);

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.ink,
        side: BorderSide(color: colors.gold),
      ),
      onPressed: onPressed,
      child: Text(AppLocalizations.of(context).azkarCountOnBeads),
    );
  }
}

class _Flourish extends CustomPainter {
  final Color color;

  const _Flourish(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()..color = color;
    canvas.drawPath(starPath(center, 7), paint);
    for (final side in [-1.0, 1.0]) {
      canvas.drawLine(
          center + Offset(side * 14, 0), center + Offset(side * 80, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_Flourish old) => old.color != color;
}

class _CounterBar extends StatelessWidget {
  final int said, times, page, pages;
  final VoidCallback onCount;
  final VoidCallback? onPrevious, onNext;

  const _CounterBar({
    required this.said,
    required this.times,
    required this.page,
    required this.pages,
    required this.onCount,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final material = MaterialLocalizations.of(context);

    Widget label(String text) => Expanded(
          child: Text(
            localizeDigits(context, text),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.faded, fontSize: 16),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Row(
        children: [
          IconButton(
            tooltip: material.previousPageTooltip,
            icon: const Icon(Icons.chevron_left),
            color: colors.gold,
            onPressed: onPrevious,
          ),
          label('${page + 1} / $pages'),
          Semantics(
            button: true,
            label: '$said / $times',
            excludeSemantics: true,
            child: InkResponse(
              onTap: onCount,
              radius: 52,
              child: SizedBox.square(
                dimension: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Filled solid once this one has been said in full.
                    if (said >= times)
                      DecoratedBox(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: colors.gold),
                      ),
                    CircularProgressIndicator(
                      value: said / times,
                      strokeWidth: 5,
                      color: colors.gold,
                      backgroundColor: colors.gold.withValues(alpha: 0.22),
                    ),
                    Center(
                      child: Text(
                        localizeDigits(context, '$said'),
                        style: TextStyle(
                            color: said >= times ? colors.desk : colors.ink,
                            fontSize: 30),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          label('× $times'),
          IconButton(
            tooltip: material.nextPageTooltip,
            icon: const Icon(Icons.chevron_right),
            color: colors.gold,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
