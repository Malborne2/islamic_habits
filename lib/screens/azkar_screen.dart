import 'package:flutter/material.dart';
import 'package:islamic_habits/components/habit_drawer.dart';
import 'package:islamic_habits/components/paper.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/screens/azkar_reader_screen.dart';
import 'package:islamic_habits/utility/azkar.dart';
import 'package:islamic_habits/utility/habit.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';

String azkarTitle(BuildContext context, AzkarChapter chapter) {
  final l10n = AppLocalizations.of(context);
  return switch (chapter.id) {
    'morning' => l10n.azkarMorning,
    'evening' => l10n.azkarEvening,
    'afterPrayer' => l10n.azkarAfterPrayer,
    'sleep' => l10n.azkarSleep,
    _ => l10n.azkarWake,
  };
}

/// The contents page: the daily sets and how far each has been read today.
class AzkarScreen extends StatefulWidget {
  final List<Habit> habits;

  const AzkarScreen({super.key, required this.habits});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  List<(AzkarChapter, int, int)> _chapters = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = DateTime.now();
    final chapters = <(AzkarChapter, int, int)>[];
    for (final chapter in await loadAzkar()) {
      final counts = await AzkarStore.counts(chapter, now);
      final steps = azkarSteps(chapter.items);
      final done = steps
          .where((step) =>
              step.every((i) => counts[i] >= chapter.items[i].count))
          .length;
      chapters.add((chapter, done, steps.length));
    }
    if (mounted) setState(() => _chapters = chapters);
  }

  Future<void> _open(AzkarChapter chapter) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) =>
            AzkarReaderScreen(chapter: chapter, habits: widget.habits)));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PaperColors.of(context);

    return Scaffold(
      backgroundColor: colors.desk,
      appBar: PaperAppBar(title: l10n.navAzkar),
      drawer: HabitDrawer(habits: widget.habits),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ScrollSheet(
            child: ListView.separated(
              itemCount: _chapters.length,
              separatorBuilder: (_, __) =>
                  Divider(color: colors.gold.withValues(alpha: 0.5)),
              itemBuilder: (context, index) {
                final (chapter, done, total) = _chapters[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: StarBadge(localizeDigits(context, '${index + 1}'),
                      filled: done == total),
                  title: Text(azkarTitle(context, chapter),
                      style: TextStyle(color: colors.ink, fontSize: 21)),
                  trailing: Text(
                    localizeDigits(context, '$done / $total'),
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: colors.faded, fontSize: 15),
                  ),
                  onTap: () => _open(chapter),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
