// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'عادات اسلامی';

  @override
  String get navHome => 'خانه';

  @override
  String get navPrayerTimes => 'اوقات نماز';

  @override
  String get navAllHabits => 'همه عادات';

  @override
  String get navFivePrayers => 'پنج نماز';

  @override
  String get navAddHabit => 'افزودن عادت جدید';

  @override
  String get editHabitTitle => 'ویرایش عادت';

  @override
  String get editHabitAction => 'ویرایش عادت';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get navAzkar => 'اذکار';

  @override
  String get azkarReset => 'شروع دوباره';

  @override
  String get azkarMorning => 'اذکار صبح';

  @override
  String get azkarEvening => 'اذکار شام';

  @override
  String get azkarAfterPrayer => 'اذکار بعد از نماز';

  @override
  String get azkarSleep => 'اذکار خواب';

  @override
  String get azkarWake => 'اذکار بیداری';

  @override
  String get azkarAddHabit => 'افزودن به عادت‌های روزانه';

  @override
  String get azkarHabitAdded => 'به عادت‌ها اضافه شد';

  @override
  String reminderAfterPrayer(String prayer) {
    return 'بعد از $prayer';
  }

  @override
  String get settingsTheme => 'پوسته';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تاریک';

  @override
  String get settingsStartOfWeek => 'آغاز هفته';

  @override
  String get settingsWidgetTransparency => 'شفافیت ابزارک صفحه اصلی';

  @override
  String get settingsPrayerTimeSettings => 'تنظیمات اوقات نماز';

  @override
  String get settingsPrayerTimeSettingsSubtitle =>
      'مکان، روش محاسبه و یادآورهای نماز';

  @override
  String get settingsBackupRestore => 'پشتیبان‌گیری و بازیابی';

  @override
  String get settingsBackupRestoreSubtitle =>
      'داده‌های عادات خود را برون‌بری یا بازیابی کنید';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsLanguageSystem => 'زبان گوشی';

  @override
  String get todayHabits => 'عادات امروز';

  @override
  String todayProgress(int completed, int total) {
    return 'امروز: $completed از $total عادت انجام شد';
  }

  @override
  String longestStreak(String daysText, String habitName) {
    return 'طولانی‌ترین زنجیره: $daysText · $habitName';
  }

  @override
  String get save => 'ذخیره';

  @override
  String get cancel => 'لغو';

  @override
  String get unsavedChangesTitle => 'تغییرات ذخیره‌نشده';

  @override
  String get unsavedChangesMessage =>
      'تغییرات ذخیره‌نشده‌ای در تنظیمات نماز دارید. آیا می‌خواهید پیش از خروج آن‌ها را ذخیره کنید؟';

  @override
  String get discardChanges => 'نادیده گرفتن';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'ویرایش';

  @override
  String get archive => 'بایگانی';

  @override
  String get unarchive => 'بازگردانی';

  @override
  String get archivedHabits => 'عادت‌های بایگانی‌شده';

  @override
  String get noArchivedHabits => 'عادت بایگانی‌شده‌ای نیست';

  @override
  String get archivedHabitsHint =>
      'عادت‌های بایگانی‌شده سابقه خود را نگه می‌دارند اما از صفحه اصلی و آمار پنهان می‌شوند.';

  @override
  String get habitIcon => 'نماد';

  @override
  String get chooseIcon => 'انتخاب نماد';

  @override
  String get removeIcon => 'حذف نماد';

  @override
  String get deleteHabitTitle => 'حذف عادت؟';

  @override
  String deleteHabitMessage(String name) {
    return '«$name» و تمام سابقه آن برای همیشه حذف می‌شود. این کار قابل بازگشت نیست.';
  }

  @override
  String get habitDeleted => 'عادت حذف شد';

  @override
  String get habitArchived => 'عادت بایگانی شد';

  @override
  String get habitRestored => 'عادت بازگردانده شد';

  @override
  String get setValue => 'تنظیم';

  @override
  String get exportBackup => 'برون‌بری پشتیبان';

  @override
  String get restoreFromBackup => 'بازیابی از پشتیبان';

  @override
  String get habitName => 'نام عادت';

  @override
  String get successMetric => 'معیار موفقیت';

  @override
  String get yesNo => 'بله / خیر';

  @override
  String get number => 'عدد';

  @override
  String get streakTarget => 'هدف زنجیره';

  @override
  String get targetStreakDays => 'هدف زنجیره (روز)';

  @override
  String get schedule => 'برنامه';

  @override
  String get everyDay => 'هر روز';

  @override
  String get certainDaysOfWeek => 'روزهای مشخصی از هفته';

  @override
  String get timesPerWeek => 'چند بار در هفته';

  @override
  String get color => 'رنگ';

  @override
  String get saveHabit => 'ذخیره عادت';

  @override
  String get habitFajrPrayer => 'نماز فجر';

  @override
  String get habitDhuhrPrayer => 'نماز ظهر';

  @override
  String get habitAsrPrayer => 'نماز عصر';

  @override
  String get habitMaghribPrayer => 'نماز مغرب';

  @override
  String get habitIshaPrayer => 'نماز عشاء';

  @override
  String get habitRecitingQuran => 'تلاوت قرآن';

  @override
  String get todayLabel => 'امروز';

  @override
  String get prayerFajr => 'فجر';

  @override
  String get prayerDhuhr => 'ظهر';

  @override
  String get prayerAsr => 'عصر';

  @override
  String get prayerMaghrib => 'مغرب';

  @override
  String get prayerIsha => 'عشاء';

  @override
  String get notifyMode => 'اعلان';

  @override
  String get silentMode => 'بی‌صدا';

  @override
  String get adhanMode => 'اذان';

  @override
  String get weekdayMonday => 'دوشنبه';

  @override
  String get weekdayTuesday => 'سه‌شنبه';

  @override
  String get weekdayWednesday => 'چهارشنبه';

  @override
  String get weekdayThursday => 'پنجشنبه';

  @override
  String get weekdayFriday => 'جمعه';

  @override
  String get weekdaySaturday => 'شنبه';

  @override
  String get weekdaySunday => 'یکشنبه';

  @override
  String get settingsNumerals => 'شکل اعداد';

  @override
  String get numeralsWestern => 'غربی (‎0, 1, 2…‎)';

  @override
  String get numeralsEastern => 'عربی شرقی (‎٠, ١, ٢…‎)';

  @override
  String get unitPages => 'صفحه';

  @override
  String get deleteEntryTitle => 'حذف مورد';

  @override
  String get deleteEntryConfirm =>
      'آیا مطمئن هستید که می‌خواهید این مورد را برای همیشه حذف کنید؟';

  @override
  String get targetAmountLabel => 'مقدار هدف';

  @override
  String get unitLabel => 'واحد';

  @override
  String get timesPerWeekLabel => 'دفعات در هفته';

  @override
  String get restoreBackupTitle => 'بازیابی پشتیبان';

  @override
  String get restoreBackupConfirm =>
      'این کار همه عادات ذخیره‌شده در این دستگاه را با عادات پشتیبان انتخاب‌شده جایگزین می‌کند. ادامه می‌دهید؟';

  @override
  String get restoreAction => 'بازیابی';

  @override
  String get notificationPermissionDenied => 'اجازه اعلان داده نشد';

  @override
  String get prayerRemindersSubtitle =>
      'کمی پس از اقامه هر نماز، پرسیده می‌شود که آیا نماز خوانده‌اید';

  @override
  String get reminderAfterIqama => 'پرسش پس از اقامه';

  @override
  String get azkarCountOnBeads => 'شمارش با تسبیح';

  @override
  String get azkarAllAfterPrayer => 'همه اذکار بعد از نماز';

  @override
  String reminderMinutesShort(int count) {
    return '$count دقیقه';
  }

  @override
  String get sendTestReminder => 'ارسال یک یادآور آزمایشی اکنون';

  @override
  String get batteryOptimizationHint =>
      'اگر یادآورها هنوز در زمان درست نمی‌رسند، ممکن است بهینه‌سازی باتری گوشی شما آن‌ها را در پس‌زمینه به تأخیر بیندازد یا مسدود کند.';

  @override
  String get batteryOptimizationButton =>
      'این برنامه را از بهینه‌سازی باتری مستثنی کنید';

  @override
  String get exactAlarmButton => 'اجازه زمان‌بندی دقیق هشدار (توصیه‌شده)';

  @override
  String get exactAlarmGranted =>
      'زمان‌های دقیق مجاز است — یادآوری‌ها به‌موقع فعال می‌شوند.';

  @override
  String get exactAlarmNotGranted =>
      'زمان‌های دقیق هنوز مجاز نیست — صفحه تنظیمات سیستم که اکنون باز شد را امتحان کنید.';

  @override
  String get adhanTakbeerOnlyLabel => 'فقط تکبیر';

  @override
  String get adhanTakbeerOnlyHint =>
      'به‌جای پخش کامل ضبط، بعد از تکبیر ابتدایی متوقف شود';

  @override
  String get adhanVoiceLabel => 'صدای اذان';

  @override
  String get adhanVoiceHint =>
      'برای نمازهایی که روی نماد بلندگو (اذان) در صفحه اوقات نماز تنظیم شده‌اند استفاده می‌شود.';

  @override
  String get takbeerOnly => 'فقط تکبیر';

  @override
  String get fullAdhan => 'اذان کامل';

  @override
  String get testAdhanVoice => 'آزمایش این صدا';

  @override
  String get adhanAudioMissing =>
      'هنوز فایل صوتی برای این صدا اضافه نشده است — برای شنیدن آن، آن را در android/app/src/main/res/raw قرار دهید.';

  @override
  String get locationLabel => 'مکان';

  @override
  String get cityLabel => 'شهر';

  @override
  String get latitudeLabel => 'عرض جغرافیایی';

  @override
  String get longitudeLabel => 'طول جغرافیایی';

  @override
  String get citySearchHint => 'جستجوی شهر';

  @override
  String get cityNotFoundPrompt => 'شهر خود را پیدا نمی‌کنید؟';

  @override
  String get pickOnMap => 'انتخاب روی نقشه';

  @override
  String get noCitiesFound => 'هیچ شهری یافت نشد';

  @override
  String get mapPickerTitle => 'انتخاب مکان';

  @override
  String get mapPickerInstructions =>
      'برای تعیین مکان محاسبه اوقات نماز، هر جایی از نقشه را لمس کنید';

  @override
  String get useThisLocation => 'استفاده از این مکان';

  @override
  String get customLocationLabel => 'مکان سفارشی';

  @override
  String get calculationMethodLabel => 'روش محاسبه';

  @override
  String get madhabLabel => 'مذهب (محاسبه عصر)';

  @override
  String get shafiLabel => 'شافعی';

  @override
  String get hanafiLabel => 'حنفی';

  @override
  String get manualCorrectionLabel => 'تصحیح دستی (دقیقه)';

  @override
  String get adjFajr => 'فجر';

  @override
  String get adjDhuhr => 'ظهر';

  @override
  String get adjAsr => 'عصر';

  @override
  String get adjMaghrib => 'مغرب';

  @override
  String get adjIsha => 'عشاء';

  @override
  String get cityDoha => 'دوحه';

  @override
  String get cityMecca => 'مکه';

  @override
  String get cityMedina => 'مدینه';

  @override
  String get cityCairo => 'قاهره';

  @override
  String get cityIstanbul => 'استانبول';

  @override
  String get cityJakarta => 'جاکارتا';

  @override
  String get cityKarachi => 'کراچی';

  @override
  String get cityLondon => 'لندن';

  @override
  String get cityNewYork => 'نیویورک';

  @override
  String get cityCustom => 'سفارشی';

  @override
  String get notificationPrayerTimeTitle => 'وقت نماز';

  @override
  String notificationPrayerTimeBody(String prayerName) {
    return 'وقت $prayerName فرا رسیده است';
  }

  @override
  String get notificationReminderTitle => 'یادآور نماز';

  @override
  String notificationReminderBody(String prayerName) {
    return 'آیا $prayerName را خوانده‌اید؟';
  }

  @override
  String get notificationYes => 'بله';

  @override
  String get notificationNo => 'خیر';

  @override
  String get weekdayMonShort => 'دوشنبه';

  @override
  String get weekdayTueShort => 'سه‌شنبه';

  @override
  String get weekdayWedShort => 'چهارشنبه';

  @override
  String get weekdayThuShort => 'پنجشنبه';

  @override
  String get weekdayFriShort => 'جمعه';

  @override
  String get weekdaySatShort => 'شنبه';

  @override
  String get weekdaySunShort => 'یکشنبه';

  @override
  String get pickAtLeastOneDay => 'حداقل یک روز از هفته را انتخاب کنید';

  @override
  String get setValueTitle => 'تنظیم مقدار';

  @override
  String setUnitTitle(String unit) {
    return 'تنظیم $unit';
  }

  @override
  String get metricCurrentStreak => 'زنجیره فعلی';

  @override
  String get metricStreakTarget => 'هدف زنجیره';

  @override
  String get metricMaximumStreak => 'طولانی‌ترین زنجیره';

  @override
  String get metricSuccessPercentage => 'درصد موفقیت';

  @override
  String get metricWeeklyAverage => 'میانگین هفتگی';

  @override
  String get metricMonthlyAverage => 'میانگین ماهانه';

  @override
  String get backupDescription =>
      'تمام داده‌های عادات به‌صورت محلی روی این دستگاه ذخیره می‌شوند. برای نگه‌داشتن یک نسخه یا انتقال آن به دستگاه دیگر، مثلاً با اشتراک‌گذاری در فضای ابری یا ایمیل، یک فایل پشتیبان برون‌بری کنید.';

  @override
  String exportFailed(String error) {
    return 'برون‌بری ناموفق بود: $error';
  }

  @override
  String importFailed(String error) {
    return 'درون‌ریزی ناموفق بود: $error';
  }

  @override
  String restoredCount(int count) {
    return '$count عادت بازیابی شد';
  }

  @override
  String get shareBackupText => 'پشتیبان عادات اسلامی';

  @override
  String get valueAddedSuccess => 'مقدار جدید با موفقیت افزوده شد';

  @override
  String get prayerSunrise => 'طلوع آفتاب';

  @override
  String get methodMuslimWorldLeague => 'رابطه جهانی اسلامی';

  @override
  String get methodEgyptian => 'مصری';

  @override
  String get methodKarachi => 'کراچی';

  @override
  String get methodUmmAlQura => 'ام القری';

  @override
  String get methodDubai => 'دبی';

  @override
  String get methodMoonSightingCommittee => 'کمیته رؤیت هلال';

  @override
  String get methodNorthAmerica => 'آمریکای شمالی';

  @override
  String get methodKuwait => 'کویت';

  @override
  String get methodQatar => 'قطر';

  @override
  String get methodSingapore => 'سنگاپور';

  @override
  String get methodTurkey => 'ترکیه';

  @override
  String get methodTehran => 'تهران';

  @override
  String get methodOther => 'سایر';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روز',
      one: '$count روز',
    );
    return '$_temp0';
  }

  @override
  String nextPrayerCountdownHm(int hours, int minutes) {
    return '$hours ساعت و $minutes دقیقه دیگر';
  }

  @override
  String nextPrayerCountdownM(int minutes) {
    return '$minutes دقیقه دیگر';
  }

  @override
  String get customColor => 'رنگ سفارشی';

  @override
  String get selectColor => 'انتخاب';

  @override
  String get navStatistics => 'آمار';

  @override
  String get reminderLabel => 'یادآور';

  @override
  String get reminderEnabledLabel => 'یادآور عادت';

  @override
  String get reminderEnabledSubtitle =>
      'در زمان انتخابی خود و در روزهای تعیین‌شدهٔ این عادت اعلان دریافت کنید';

  @override
  String get reminderTimeLabel => 'زمان یادآور';

  @override
  String get reminderIndependentHint =>
      'این یادآور جدا از یادآورهای نماز است و حتی وقتی یادآورهای نماز خاموش باشند کار می‌کند.';

  @override
  String reminderDailyAt(String time) {
    return 'ساعت $time';
  }

  @override
  String get reminderOff => 'خاموش';

  @override
  String get notificationHabitReminderTitle => 'یادآور عادت';

  @override
  String notificationHabitReminderBody(String habitName) {
    return 'وقت $habitName است';
  }

  @override
  String get enterName => 'نامی وارد کنید';

  @override
  String get enterNumberGreaterThanZero => 'عددی بزرگ‌تر از ۰ وارد کنید';

  @override
  String get enterNumberOneToSeven => 'عددی از ۱ تا ۷ وارد کنید';

  @override
  String get onboardingSkip => 'رد کردن';

  @override
  String get onboardingNext => 'بعدی';

  @override
  String get onboardingGetStarted => 'شروع کنید';

  @override
  String get onboardingWelcomeTitle => 'به Islamic Habits خوش آمدید';

  @override
  String get onboardingWelcomeBody =>
      'روتینی منظم حول نماز، قرآن و عاداتی که برایتان مهم‌اند بسازید.';

  @override
  String get onboardingHabitsTitle => 'روزی یک لمس';

  @override
  String get onboardingHabitsBody =>
      'عادت‌های بله/خیر و عددی را دنبال کنید، رنگ خود را انتخاب کنید و پیشرفتتان را در یک نگاه ببینید.';

  @override
  String get onboardingPrayerTitle => 'اوقات نماز، هر جا که باشید';

  @override
  String get onboardingPrayerBody =>
      'از میان هزاران شهر انتخاب کنید یا مکان دقیق خود را برای اوقات نماز دقیق مشخص کنید.';

  @override
  String get onboardingRemindersTitle => 'یادآورهایی متناسب با روز شما';

  @override
  String get onboardingRemindersBody =>
      'برای هر عادت یادآور تنظیم کنید و مستقیماً از اعلان بله یا خیر پاسخ دهید.';

  @override
  String get onboardingStatsTitle => 'پیشرفت خود را ببینید';

  @override
  String get onboardingStatsBody =>
      'نمودارها، زنجیره‌ها و نرخ موفقیت به شما کمک می‌کنند انگیزه بمانید و بدانید چه چیزی نیاز به توجه دارد.';

  @override
  String get onboardingTasbeehTitle => 'شمارنده تسبیح';

  @override
  String get onboardingTasbeehBody =>
      'مهره را بکشید تا ذکرتان را بشمارید، یک ذکر آماده انتخاب کنید و مهره را با رنگ‌ها و نقش‌ها شخصی‌سازی کنید.';

  @override
  String get statisticsOverallSuccess => 'موفقیت کلی';

  @override
  String get statisticsOverallSuccessSubtitle => 'در تمام روزهای ثبت‌شده عادت';

  @override
  String get statisticsBestStreak => 'بهترین زنجیره';

  @override
  String get statisticsTotalHabits => 'عادت‌ها';

  @override
  String get statisticsDailyCompletion => 'تکمیل روزانه';

  @override
  String get statisticsDailyCompletionSubtitle =>
      'تکمیل عادت‌های شما در ۳۰ روز گذشته';

  @override
  String get statisticsWeeklyProgress => 'پیشرفت هفتگی';

  @override
  String get statisticsWeeklyProgressSubtitle =>
      'میانگین تکمیل در چهار هفته گذشته';

  @override
  String get statisticsMonthlyProgress => 'پیشرفت ماهانه';

  @override
  String get statisticsMonthlyProgressSubtitle =>
      'میانگین تکمیل در شش ماه گذشته';

  @override
  String get statisticsBreakdown => 'تفکیک عادت‌ها';

  @override
  String get statisticsBreakdownSubtitle =>
      'روزهای تکمیل‌شده، ازدست‌رفته و ثبت‌نشده در ۳۰ روز گذشته';

  @override
  String get statisticsSuccess => 'تکمیل‌شده';

  @override
  String get statisticsMissed => 'ازدست‌رفته';

  @override
  String get statisticsNoData => 'بدون داده';

  @override
  String get statisticsHabitPerformance => 'عملکرد عادت‌ها';

  @override
  String get statisticsNoDataTitle => 'هنوز داده‌ای نیست';

  @override
  String get statisticsNoDataBody =>
      'برای دیدن نمودارها، زنجیره‌ها و نرخ موفقیت، ثبت عادت‌هایتان را شروع کنید.';

  @override
  String get navTasbeeh => 'تسبیح';

  @override
  String get tasbeehHint =>
      'به هر جهتی بکشید — دانه بعدی از تاریکی پدیدار می‌شود';

  @override
  String get tasbeehReset => 'بازنشانی';

  @override
  String get tasbeehGoalReached => 'هدف محقق شد — پذیرفته باد';

  @override
  String get tasbeehKeepGoing => 'ادامه بده';

  @override
  String get tasbeehMix => 'مخلوط';

  @override
  String get tasbeehChooseTitle => 'نوع تسبیح را انتخاب کنید';

  @override
  String get tasbeehPresetAfterPrayerTitle => 'تسبیح پس از نماز';

  @override
  String get tasbeehPresetGeneralTitle => 'تسبیح عمومی';

  @override
  String get tasbeehPresetSalawatTitle => 'صلوات بر پیامبر ﷺ';

  @override
  String get tasbeehPresetBaqiyatTitle => 'باقیات الصالحات';

  @override
  String get tasbeehPresetIstighfarTitle => 'استغفار';

  @override
  String get tasbeehPresetDuaYunusTitle => 'دعای یونس ﷺ';

  @override
  String get tasbeehPresetKalimatanTitle => 'کلمتان (دو کلمه)';

  @override
  String get tasbeehColors => 'رنگ‌ها';

  @override
  String get tasbeehPatterns => 'الگوها';

  @override
  String tasbeehUnlockAtStreak(int days) {
    return 'با رکورد $days روزه باز می‌شود';
  }

  @override
  String get tasbeehLockedHint =>
      'موارد قفل‌شده با طولانی‌ترین رکورد عادت شما باز می‌شوند.';

  @override
  String tasbeehDaysShort(int days) {
    return '$days روز';
  }

  @override
  String get reorderHabitsAction => 'تغییر ترتیب عادت‌ها';

  @override
  String get reorderHabitsHint =>
      'برای تغییر ترتیب، عادت را از دستگیره بکشید یا از فلش‌ها استفاده کنید.';

  @override
  String get reorderDoneAction => 'انجام شد';

  @override
  String get moveHabitUp => 'انتقال به بالا';

  @override
  String get moveHabitDown => 'انتقال به پایین';

  @override
  String get autoPrayerSettingsLabel => 'تنظیمات خودکار';

  @override
  String get autoPrayerSettingsHint =>
      'بر اساس کشور شهر شما انتخاب می‌شود. برای تنظیم دستی خاموش کنید.';

  @override
  String get iqamaLabel => 'اقامه';

  @override
  String get iqamaInLabel => 'اقامه تا';

  @override
  String get nextPrayerLabel => 'نماز بعدی';

  @override
  String get channelPrayerReminders => 'یادآور نماز';

  @override
  String get channelPrayerRemindersDescription =>
      'می‌پرسد نماز خوانده‌اید تا ثبت شود';

  @override
  String get channelAdhan => 'اذان';

  @override
  String get channelAdhanDescription => 'هنگام وقت نماز اذان پخش می‌کند';

  @override
  String get channelHabitReminders => 'یادآور عادت‌ها';

  @override
  String get channelHabitRemindersDescription => 'یادآوری عادت‌های شما';

  @override
  String get notificationsOffHint =>
      'اعلان‌ها خاموش است، پس چیزی دریافت نمی‌کنید.';

  @override
  String get turnOnNotifications => 'روشن کردن';

  @override
  String get habitFasting => 'روزه';

  @override
  String get fastingDaysTitle => 'روزهای روزه';

  @override
  String get fastMonThu => 'دوشنبه و پنجشنبه';

  @override
  String get fastWhiteDays => 'ایام‌البیض (۱۳، ۱۴، ۱۵)';

  @override
  String get fastTasuaAshura => 'تاسوعا و عاشورا';

  @override
  String get fastArafah => 'روز عرفه';

  @override
  String get fastWhiteDay => 'ایام‌البیض';

  @override
  String get fastTasua => 'تاسوعا';

  @override
  String get fastAshura => 'عاشورا';

  @override
  String get notificationFastingTitle => 'فردا روز روزه است';

  @override
  String notificationFastingBody(String reason, String time) {
    return '$reason. سحری تا ساعت $time.';
  }

  @override
  String get settingsHijriAdjustment => 'تنظیم تاریخ قمری';

  @override
  String get navRamadan => 'رمضان';

  @override
  String get ramadanDaysUntil => 'روزهای مانده تا رمضان';

  @override
  String get ramadanDay => 'روز رمضان';

  @override
  String get habitTaraweeh => 'نماز تراویح';

  @override
  String get ramadanTaraweehHint => 'هر شب رمضان';

  @override
  String get ramadanKhatma => 'ختم قرآن';

  @override
  String get ramadanKhatmaHint => 'هدف عادت قرائت قرآن را در رمضان بالا می‌برد';

  @override
  String get ramadanDailyGoal => 'هدف روزانه در رمضان';

  @override
  String ramadanPagesPerDay(int pages) {
    return 'روزی $pages صفحه';
  }

  @override
  String ramadanPagesRead(int read, int total) {
    return '$read صفحه از $total خوانده شد';
  }

  @override
  String ramadanPagesToFinish(int pages) {
    return 'برای تمام کردن، روزی $pages صفحه';
  }

  @override
  String get ramadanPlanHint => 'همهٔ این موارد با عید پایان می‌یابد.';

  @override
  String get ramadanReminders => 'یادآوری پیش از رمضان';

  @override
  String get ramadanRemindersHint => 'یک هفته پیش و شب قبل';

  @override
  String get notificationRamadanWeekTitle => 'یک هفته تا رمضان مانده است';

  @override
  String get notificationRamadanWeekBody => 'برای تنظیم برنامه‌تان باز کنید.';

  @override
  String get notificationRamadanEveTitle => 'انتظار می‌رود فردا اول رمضان باشد';

  @override
  String notificationRamadanEveBody(String time) {
    return 'سحر ساعت $time تمام می‌شود.';
  }

  @override
  String get iqamaAfterAdhanTab => 'اقامه پس از اذان';

  @override
  String get iqamaSoundOption => 'صدا';

  @override
  String get iqamaVibrateOption => 'لرزش';

  @override
  String get iqamaSilentOption => 'بی‌صدا';

  @override
  String get iqamaTimesLabel => 'زمان‌های اقامه';

  @override
  String get askPrayedLabel => 'بپرس نماز خواندی';

  @override
  String minutesAfterIqama(String minutes) {
    return '$minutes دقیقه پس از اقامه';
  }

  @override
  String get differentPerPrayer => 'متفاوت برای هر نماز';

  @override
  String get iqamaAlertLabel => 'پیش از اقامه';

  @override
  String get notificationIqamaTitle => 'اقامه نزدیک است';

  @override
  String notificationIqamaBody(String prayer, int minutes) {
    return 'اقامهٔ $prayer تا $minutes دقیقهٔ دیگر';
  }
}
