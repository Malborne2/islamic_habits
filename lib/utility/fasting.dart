import 'package:islamic_habits/utility/hijri_date.dart';

/// The fasts a user can choose between.
const kFastMonThu = 'monThu';
const kFastWhiteDays = 'whiteDays';
const kFastTasuaAshura = 'tasuaAshura';
const kFastArafah = 'arafah';

const kFastingOptions = [
  kFastMonThu,
  kFastWhiteDays,
  kFastTasuaAshura,
  kFastArafah,
];

/// Why a day is a day of fasting.
enum FastingReason { monday, thursday, whiteDay, tasua, ashura, arafah }

/// The reasons among [options] to fast on [date], the most particular first.
/// Empty when there is none, and on days that are not for voluntary fasting:
/// Ramadan, both Eids and the days of Tashriq.
List<FastingReason> fastingReasons(DateTime date, Iterable<String> options) {
  final hijri = hijriOf(date);
  final month = hijri.hMonth, day = hijri.hDay;
  if (month == 9 ||
      (month == 10 && day == 1) ||
      (month == 12 && day >= 10 && day <= 13)) {
    return const [];
  }
  return [
    if (options.contains(kFastArafah) && month == 12 && day == 9)
      FastingReason.arafah,
    if (options.contains(kFastTasuaAshura) && month == 1) ...[
      if (day == 9) FastingReason.tasua,
      if (day == 10) FastingReason.ashura,
    ],
    if (options.contains(kFastWhiteDays) && day >= 13 && day <= 15)
      FastingReason.whiteDay,
    if (options.contains(kFastMonThu)) ...[
      if (date.weekday == DateTime.monday) FastingReason.monday,
      if (date.weekday == DateTime.thursday) FastingReason.thursday,
    ],
  ];
}
