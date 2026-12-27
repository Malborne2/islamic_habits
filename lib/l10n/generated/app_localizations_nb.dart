// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'Islamske Vaner';

  @override
  String get navHome => 'Hjem';

  @override
  String get navPrayerTimes => 'Bønnetider';

  @override
  String get navAllHabits => 'Alle vaner';

  @override
  String get navFivePrayers => 'De fem bønnene';

  @override
  String get navAddHabit => 'Legg til ny vane';

  @override
  String get editHabitTitle => 'Rediger vane';

  @override
  String get editHabitAction => 'Rediger vane';

  @override
  String get settingsTitle => 'Innstillinger';

  @override
  String get navAzkar => 'Adhkar';

  @override
  String get azkarReset => 'Start på nytt';

  @override
  String get azkarMorning => 'Morgenens adhkar';

  @override
  String get azkarEvening => 'Kveldens adhkar';

  @override
  String get azkarAfterPrayer => 'Etter bønnen';

  @override
  String get azkarSleep => 'Før søvnen';

  @override
  String get azkarWake => 'Når du våkner';

  @override
  String get azkarAddHabit => 'Legg til som daglig vane';

  @override
  String get azkarHabitAdded => 'Lagt til i vanene dine';

  @override
  String reminderAfterPrayer(String prayer) {
    return 'Etter $prayer';
  }

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Lyst';

  @override
  String get themeDark => 'Mørkt';

  @override
  String get settingsStartOfWeek => 'Ukens start';

  @override
  String get settingsWidgetTransparency =>
      'Gjennomsiktighet for startskjerm-widget';

  @override
  String get settingsPrayerTimeSettings => 'Innstillinger for bønnetider';

  @override
  String get settingsPrayerTimeSettingsSubtitle =>
      'Sted, beregningsmetode og bønnepåminnelser';

  @override
  String get settingsBackupRestore => 'Sikkerhetskopi og gjenoppretting';

  @override
  String get settingsBackupRestoreSubtitle =>
      'Eksporter eller gjenopprett vanedataene dine';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLanguageSystem => 'Telefonens språk';

  @override
  String get todayHabits => 'Dagens vaner';

  @override
  String todayProgress(int completed, int total) {
    return 'I dag: $completed / $total vaner fullført';
  }

  @override
  String longestStreak(String daysText, String habitName) {
    return 'Lengste rekke: $daysText · $habitName';
  }

  @override
  String get save => 'Lagre';

  @override
  String get cancel => 'Avbryt';

  @override
  String get unsavedChangesTitle => 'Ulagrede endringer';

  @override
  String get unsavedChangesMessage =>
      'Du har ulagrede endringer i bønneinnstillingene. Vil du lagre dem før du går?';

  @override
  String get discardChanges => 'Forkast';

  @override
  String get delete => 'Slett';

  @override
  String get edit => 'Rediger';

  @override
  String get archive => 'Arkiver';

  @override
  String get unarchive => 'Gjenopprett';

  @override
  String get archivedHabits => 'Arkiverte vaner';

  @override
  String get noArchivedHabits => 'Ingen arkiverte vaner';

  @override
  String get archivedHabitsHint =>
      'Arkiverte vaner beholder historikken, men skjules fra Hjem og statistikk.';

  @override
  String get habitIcon => 'Ikon';

  @override
  String get chooseIcon => 'Velg ikon';

  @override
  String get removeIcon => 'Fjern ikon';

  @override
  String get deleteHabitTitle => 'Slette vanen?';

  @override
  String deleteHabitMessage(String name) {
    return '«$name» og hele historikken slettes permanent. Dette kan ikke angres.';
  }

  @override
  String get habitDeleted => 'Vanen er slettet';

  @override
  String get habitArchived => 'Vanen er arkivert';

  @override
  String get habitRestored => 'Vanen er gjenopprettet';

  @override
  String get setValue => 'Angi';

  @override
  String get exportBackup => 'Eksporter sikkerhetskopi';

  @override
  String get restoreFromBackup => 'Gjenopprett fra sikkerhetskopi';

  @override
  String get habitName => 'Vanens navn';

  @override
  String get successMetric => 'Suksessmål';

  @override
  String get yesNo => 'Ja / Nei';

  @override
  String get number => 'Tall';

  @override
  String get streakTarget => 'Rekkemål';

  @override
  String get targetStreakDays => 'Rekkemål (dager)';

  @override
  String get schedule => 'Tidsplan';

  @override
  String get everyDay => 'Hver dag';

  @override
  String get certainDaysOfWeek => 'Bestemte ukedager';

  @override
  String get timesPerWeek => 'Et antall ganger per uke';

  @override
  String get color => 'Farge';

  @override
  String get saveHabit => 'Lagre vane';

  @override
  String get habitFajrPrayer => 'Fajr-bønn';

  @override
  String get habitDhuhrPrayer => 'Dhuhr-bønn';

  @override
  String get habitAsrPrayer => 'Asr-bønn';

  @override
  String get habitMaghribPrayer => 'Maghrib-bønn';

  @override
  String get habitIshaPrayer => 'Isha-bønn';

  @override
  String get habitRecitingQuran => 'Resitere Koranen';

  @override
  String get todayLabel => 'I dag';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get notifyMode => 'Varsle';

  @override
  String get silentMode => 'Stille';

  @override
  String get adhanMode => 'Adhan';

  @override
  String get weekdayMonday => 'Mandag';

  @override
  String get weekdayTuesday => 'Tirsdag';

  @override
  String get weekdayWednesday => 'Onsdag';

  @override
  String get weekdayThursday => 'Torsdag';

  @override
  String get weekdayFriday => 'Fredag';

  @override
  String get weekdaySaturday => 'Lørdag';

  @override
  String get weekdaySunday => 'Søndag';

  @override
  String get settingsNumerals => 'Tallsiffer';

  @override
  String get numeralsWestern => 'Vestlige (0, 1, 2…)';

  @override
  String get numeralsEastern => 'Østarabiske (٠, ١, ٢…)';

  @override
  String get unitPages => 'sider';

  @override
  String get deleteEntryTitle => 'Slett oppføring';

  @override
  String get deleteEntryConfirm =>
      'Er du sikker på at du vil slette denne oppføringen permanent?';

  @override
  String get targetAmountLabel => 'Målverdi';

  @override
  String get unitLabel => 'Enhet';

  @override
  String get timesPerWeekLabel => 'Ganger per uke';

  @override
  String get restoreBackupTitle => 'Gjenopprett sikkerhetskopi';

  @override
  String get restoreBackupConfirm =>
      'Dette vil erstatte alle vaner som er lagret på denne enheten med de fra den valgte sikkerhetskopien. Fortsette?';

  @override
  String get restoreAction => 'Gjenopprett';

  @override
  String get notificationPermissionDenied =>
      'Varslingstillatelse ble ikke gitt';

  @override
  String get prayerRemindersSubtitle =>
      'Kort tid etter hver iqama, spør om du har bedt';

  @override
  String get reminderAfterIqama => 'Spør etter iqama';

  @override
  String get azkarCountOnBeads => 'Tell på perlene';

  @override
  String get azkarAllAfterPrayer => 'Alle adhkar etter bønnen';

  @override
  String reminderMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get sendTestReminder => 'Send en testpåminnelse nå';

  @override
  String get batteryOptimizationHint =>
      'Hvis påminnelser fortsatt ikke kommer til rett tid, kan telefonens batterioptimalisering forsinke eller blokkere dem i bakgrunnen.';

  @override
  String get batteryOptimizationButton =>
      'Unnta denne appen fra batterioptimalisering';

  @override
  String get exactAlarmButton => 'Tillat eksakte alarmtider (anbefalt)';

  @override
  String get exactAlarmGranted =>
      'Eksakte alarmer er tillatt — påminnelser kommer til rett tid.';

  @override
  String get exactAlarmNotGranted =>
      'Eksakte alarmer er fortsatt ikke tillatt — prøv systeminnstillingene som nettopp åpnet.';

  @override
  String get adhanTakbeerOnlyLabel => 'Kun takbir';

  @override
  String get adhanTakbeerOnlyHint =>
      'Stopp etter den innledende takbiren i stedet for å spille hele opptaket';

  @override
  String get adhanVoiceLabel => 'Adhan-stemme';

  @override
  String get adhanVoiceHint =>
      'Brukes for bønner satt til høyttaler-ikonet (adhan) på bønnetider-skjermen.';

  @override
  String get takbeerOnly => 'Kun Takbeer';

  @override
  String get fullAdhan => 'Full Adhan';

  @override
  String get testAdhanVoice => 'Test denne stemmen';

  @override
  String get adhanAudioMissing =>
      'Ingen lydfil er lagt til for denne stemmen ennå — legg den til under android/app/src/main/res/raw for å høre den.';

  @override
  String get locationLabel => 'Sted';

  @override
  String get cityLabel => 'By';

  @override
  String get latitudeLabel => 'Breddegrad';

  @override
  String get longitudeLabel => 'Lengdegrad';

  @override
  String get citySearchHint => 'Søk etter en by';

  @override
  String get cityNotFoundPrompt => 'Finner du ikke byen din?';

  @override
  String get pickOnMap => 'Velg på kart';

  @override
  String get noCitiesFound => 'Ingen byer funnet';

  @override
  String get mapPickerTitle => 'Velg et sted';

  @override
  String get mapPickerInstructions =>
      'Trykk hvor som helst på kartet for å angi stedet for bønnetider';

  @override
  String get useThisLocation => 'Bruk dette stedet';

  @override
  String get customLocationLabel => 'Egendefinert sted';

  @override
  String get calculationMethodLabel => 'Beregningsmetode';

  @override
  String get madhabLabel => 'Madhab (Asr-beregning)';

  @override
  String get shafiLabel => 'Shafi';

  @override
  String get hanafiLabel => 'Hanafi';

  @override
  String get manualCorrectionLabel => 'Manuell korreksjon (minutter)';

  @override
  String get adjFajr => 'Fajr';

  @override
  String get adjDhuhr => 'Dhuhr';

  @override
  String get adjAsr => 'Asr';

  @override
  String get adjMaghrib => 'Maghrib';

  @override
  String get adjIsha => 'Isha';

  @override
  String get cityDoha => 'Doha';

  @override
  String get cityMecca => 'Mekka';

  @override
  String get cityMedina => 'Medina';

  @override
  String get cityCairo => 'Kairo';

  @override
  String get cityIstanbul => 'Istanbul';

  @override
  String get cityJakarta => 'Jakarta';

  @override
  String get cityKarachi => 'Karachi';

  @override
  String get cityLondon => 'London';

  @override
  String get cityNewYork => 'New York';

  @override
  String get cityCustom => 'Egendefinert';

  @override
  String get notificationPrayerTimeTitle => 'Bønnetid';

  @override
  String notificationPrayerTimeBody(String prayerName) {
    return 'Det er tid for $prayerName';
  }

  @override
  String get notificationReminderTitle => 'Bønnepåminnelse';

  @override
  String notificationReminderBody(String prayerName) {
    return 'Ba du $prayerName?';
  }

  @override
  String get notificationYes => 'Ja';

  @override
  String get notificationNo => 'Nei';

  @override
  String get weekdayMonShort => 'Man';

  @override
  String get weekdayTueShort => 'Tir';

  @override
  String get weekdayWedShort => 'Ons';

  @override
  String get weekdayThuShort => 'Tor';

  @override
  String get weekdayFriShort => 'Fre';

  @override
  String get weekdaySatShort => 'Lør';

  @override
  String get weekdaySunShort => 'Søn';

  @override
  String get pickAtLeastOneDay => 'Velg minst én ukedag';

  @override
  String get setValueTitle => 'Angi verdi';

  @override
  String setUnitTitle(String unit) {
    return 'Angi $unit';
  }

  @override
  String get metricCurrentStreak => 'Nåværende rekke';

  @override
  String get metricStreakTarget => 'Rekkemål';

  @override
  String get metricMaximumStreak => 'Lengste rekke';

  @override
  String get metricSuccessPercentage => 'Suksessrate';

  @override
  String get metricWeeklyAverage => 'Ukentlig gjennomsnitt';

  @override
  String get metricMonthlyAverage => 'Månedlig gjennomsnitt';

  @override
  String get backupDescription =>
      'Alle vanedata lagres lokalt på denne enheten. Eksporter en sikkerhetskopi for å beholde en kopi eller flytte den til en annen enhet, for eksempel ved å dele den til en skylagring eller e-post.';

  @override
  String exportFailed(String error) {
    return 'Eksport mislyktes: $error';
  }

  @override
  String importFailed(String error) {
    return 'Import mislyktes: $error';
  }

  @override
  String restoredCount(int count) {
    return 'Gjenopprettet $count vane(r)';
  }

  @override
  String get shareBackupText => 'Sikkerhetskopi av Islamske Vaner';

  @override
  String get valueAddedSuccess => 'Ny verdi lagt til';

  @override
  String get prayerSunrise => 'Soloppgang';

  @override
  String get methodMuslimWorldLeague => 'Muslim World League';

  @override
  String get methodEgyptian => 'Egyptisk';

  @override
  String get methodKarachi => 'Karachi';

  @override
  String get methodUmmAlQura => 'Umm al-Qura';

  @override
  String get methodDubai => 'Dubai';

  @override
  String get methodMoonSightingCommittee => 'Månesiktingskomiteen';

  @override
  String get methodNorthAmerica => 'Nord-Amerika';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkey => 'Tyrkia';

  @override
  String get methodTehran => 'Teheran';

  @override
  String get methodOther => 'Annet';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dager',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String nextPrayerCountdownHm(int hours, int minutes) {
    return 'om ${hours}t ${minutes}m';
  }

  @override
  String nextPrayerCountdownM(int minutes) {
    return 'om ${minutes}m';
  }

  @override
  String get customColor => 'Egendefinert farge';

  @override
  String get selectColor => 'Velg';

  @override
  String get navStatistics => 'Statistikk';

  @override
  String get reminderLabel => 'Påminnelse';

  @override
  String get reminderEnabledLabel => 'Vanepåminnelse';

  @override
  String get reminderEnabledSubtitle =>
      'Få et varsel på tidspunktet du velger på dagene vanen er planlagt';

  @override
  String get reminderTimeLabel => 'Påminnelsestid';

  @override
  String get reminderIndependentHint =>
      'Denne påminnelsen er separat fra bønnepåminnelsene og fungerer selv når bønnepåminnelsene er av.';

  @override
  String reminderDailyAt(String time) {
    return 'Kl. $time';
  }

  @override
  String get reminderOff => 'Av';

  @override
  String get notificationHabitReminderTitle => 'Vanevarsel';

  @override
  String notificationHabitReminderBody(String habitName) {
    return 'Tid for $habitName';
  }

  @override
  String get enterName => 'Skriv inn et navn';

  @override
  String get enterNumberGreaterThanZero => 'Skriv inn et tall større enn 0';

  @override
  String get enterNumberOneToSeven => 'Skriv inn et tall fra 1 til 7';

  @override
  String get onboardingSkip => 'Hopp over';

  @override
  String get onboardingNext => 'Neste';

  @override
  String get onboardingGetStarted => 'Kom i gang';

  @override
  String get onboardingWelcomeTitle => 'Velkommen til Islamic Habits';

  @override
  String get onboardingWelcomeBody =>
      'Bygg en jevn rutine rundt bønn, Koranen og vanene som betyr noe for deg.';

  @override
  String get onboardingHabitsTitle => 'Ett trykk om dagen';

  @override
  String get onboardingHabitsBody =>
      'Følg ja/nei- og tallvaner, velg dine egne farger og se fremgangen din med et blikk.';

  @override
  String get onboardingPrayerTitle => 'Bønnetider, uansett hvor du er';

  @override
  String get onboardingPrayerBody =>
      'Velg blant tusenvis av byer eller velg din nøyaktige posisjon for korrekte bønnetider.';

  @override
  String get onboardingRemindersTitle => 'Påminnelser som passer dagen din';

  @override
  String get onboardingRemindersBody =>
      'Sett en påminnelse for enhver vane og svar ja eller nei direkte fra varselet.';

  @override
  String get onboardingStatsTitle => 'Se fremgangen din';

  @override
  String get onboardingStatsBody =>
      'Diagrammer, rekker og suksessrater hjelper deg å holde motivasjonen oppe og se hva som trenger oppmerksomhet.';

  @override
  String get onboardingTasbeehTitle => 'Tasbeeh-teller';

  @override
  String get onboardingTasbeehBody =>
      'Sveip perlen for å telle dhikr, velg et ferdig sett, og tilpass perlen med farger og mønstre.';

  @override
  String get statisticsOverallSuccess => 'Samlet suksess';

  @override
  String get statisticsOverallSuccessSubtitle =>
      'På tvers av alle registrerte vanedager';

  @override
  String get statisticsBestStreak => 'Beste rekke';

  @override
  String get statisticsTotalHabits => 'Vaner';

  @override
  String get statisticsDailyCompletion => 'Daglig fullføring';

  @override
  String get statisticsDailyCompletionSubtitle =>
      'Fullføringen av vanene dine de siste 30 dagene';

  @override
  String get statisticsWeeklyProgress => 'Ukentlig fremgang';

  @override
  String get statisticsWeeklyProgressSubtitle =>
      'Gjennomsnittlig fullføring de siste fire ukene';

  @override
  String get statisticsMonthlyProgress => 'Månedlig fremgang';

  @override
  String get statisticsMonthlyProgressSubtitle =>
      'Gjennomsnittlig fullføring de siste seks månedene';

  @override
  String get statisticsBreakdown => 'Vanedetaljer';

  @override
  String get statisticsBreakdownSubtitle =>
      'Fullførte, tapte og uregistrerte vanedager de siste 30 dagene';

  @override
  String get statisticsSuccess => 'Fullført';

  @override
  String get statisticsMissed => 'Tapt';

  @override
  String get statisticsNoData => 'Ingen data';

  @override
  String get statisticsHabitPerformance => 'Vaneresultater';

  @override
  String get statisticsNoDataTitle => 'Ingen data ennå';

  @override
  String get statisticsNoDataBody =>
      'Begynn å registrere vanene dine for å se diagrammer, rekker og suksessrater her.';

  @override
  String get navTasbeeh => 'Tasbih';

  @override
  String get tasbeehHint =>
      'Sveip i hvilken som helst retning — neste perle stiger opp fra mørket';

  @override
  String get tasbeehReset => 'Nullstill';

  @override
  String get tasbeehGoalReached => 'Mål nådd — måtte det bli godtatt';

  @override
  String get tasbeehKeepGoing => 'Fortsett';

  @override
  String get tasbeehMix => 'Miks';

  @override
  String get tasbeehChooseTitle => 'Velg type tasbih';

  @override
  String get tasbeehPresetAfterPrayerTitle => 'Tasbih etter bønn';

  @override
  String get tasbeehPresetGeneralTitle => 'Generell tasbih';

  @override
  String get tasbeehPresetSalawatTitle => 'Velsignelse over profeten ﷺ';

  @override
  String get tasbeehPresetBaqiyatTitle => 'Al-Baqiyat As-Salihat';

  @override
  String get tasbeehPresetIstighfarTitle => 'Istighfar';

  @override
  String get tasbeehPresetDuaYunusTitle => 'Yunus\' bønn ﷺ';

  @override
  String get tasbeehPresetKalimatanTitle => 'Kalimatan (to ord)';

  @override
  String get tasbeehColors => 'Farger';

  @override
  String get tasbeehPatterns => 'Mønstre';

  @override
  String tasbeehUnlockAtStreak(int days) {
    return 'Låses opp med en $days-dagers rekke';
  }

  @override
  String get tasbeehLockedHint =>
      'Låste elementer låses opp med din lengste vanerekke.';

  @override
  String tasbeehDaysShort(int days) {
    return '$days d';
  }

  @override
  String get reorderHabitsAction => 'Endre rekkefølge på vaner';

  @override
  String get reorderHabitsHint =>
      'Dra en vane i håndtaket eller bruk pilene for å endre rekkefølgen.';

  @override
  String get reorderDoneAction => 'Ferdig';

  @override
  String get moveHabitUp => 'Flytt opp';

  @override
  String get moveHabitDown => 'Flytt ned';

  @override
  String get autoPrayerSettingsLabel => 'Automatiske innstillinger';

  @override
  String get autoPrayerSettingsHint =>
      'Velges etter landet byen ligger i. Slå av for å stille inn selv.';

  @override
  String get iqamaLabel => 'Iqama';

  @override
  String get iqamaInLabel => 'Iqama om';

  @override
  String get nextPrayerLabel => 'Neste bønn';

  @override
  String get channelPrayerReminders => 'Bønnepåminnelser';

  @override
  String get channelPrayerRemindersDescription =>
      'Spør om du har bedt, så du kan føre det opp';

  @override
  String get channelAdhan => 'Adhan';

  @override
  String get channelAdhanDescription => 'Spiller adhan ved bønnetid';

  @override
  String get channelHabitReminders => 'Vanepåminnelser';

  @override
  String get channelHabitRemindersDescription => 'Påminnelser om vanene dine';

  @override
  String get notificationsOffHint =>
      'Varsler er slått av, så ingenting kommer frem.';

  @override
  String get turnOnNotifications => 'Slå på';

  @override
  String get habitFasting => 'Faste';

  @override
  String get fastingDaysTitle => 'Fastedager';

  @override
  String get fastMonThu => 'Mandag og torsdag';

  @override
  String get fastWhiteDays => 'De hvite dagene (13, 14, 15)';

  @override
  String get fastTasuaAshura => 'Tasu\'a og Ashura';

  @override
  String get fastArafah => 'Arafat-dagen';

  @override
  String get fastWhiteDay => 'Hvit dag';

  @override
  String get fastTasua => 'Tasu\'a';

  @override
  String get fastAshura => 'Ashura';

  @override
  String get notificationFastingTitle => 'Fastedag i morgen';

  @override
  String notificationFastingBody(String reason, String time) {
    return '$reason. Suhoor slutter kl. $time.';
  }

  @override
  String get settingsHijriAdjustment => 'Justering av hijri-dato';

  @override
  String get navRamadan => 'Ramadan';

  @override
  String get ramadanDaysUntil => 'Dager til ramadan';

  @override
  String get ramadanDay => 'Dag i ramadan';

  @override
  String get habitTaraweeh => 'Tarawih';

  @override
  String get ramadanTaraweehHint => 'Hver kveld i ramadan';

  @override
  String get ramadanKhatma => 'Lese hele Koranen';

  @override
  String get ramadanKhatmaHint => 'Øker målet for Koranvanen din under ramadan';

  @override
  String get ramadanDailyGoal => 'Daglig mål i ramadan';

  @override
  String ramadanPagesPerDay(int pages) {
    return '$pages sider om dagen';
  }

  @override
  String ramadanPagesRead(int read, int total) {
    return '$read av $total sider lest';
  }

  @override
  String ramadanPagesToFinish(int pages) {
    return '$pages sider om dagen for å bli ferdig';
  }

  @override
  String get ramadanPlanHint => 'Alt her avsluttes ved id.';

  @override
  String get ramadanReminders => 'Påminnelser før ramadan';

  @override
  String get ramadanRemindersHint => 'En uke før og kvelden før';

  @override
  String get notificationRamadanWeekTitle => 'En uke igjen til ramadan';

  @override
  String get notificationRamadanWeekBody => 'Åpne for å lage planen din.';

  @override
  String get notificationRamadanEveTitle => 'Ramadan ventes å starte i morgen';

  @override
  String notificationRamadanEveBody(String time) {
    return 'Suhur slutter $time.';
  }

  @override
  String get iqamaAfterAdhanTab => 'Iqama etter adhan';

  @override
  String get iqamaSoundOption => 'Lyd';

  @override
  String get iqamaVibrateOption => 'Vibrer';

  @override
  String get iqamaSilentOption => 'Lydløs';

  @override
  String get iqamaTimesLabel => 'Iqama-tider';

  @override
  String get askPrayedLabel => 'Spør om du har bedt';

  @override
  String minutesAfterIqama(String minutes) {
    return '$minutes min etter iqama';
  }

  @override
  String get differentPerPrayer => 'Forskjellig for hver bønn';

  @override
  String get iqamaAlertLabel => 'Før iqama';

  @override
  String get notificationIqamaTitle => 'Snart iqama';

  @override
  String notificationIqamaBody(String prayer, int minutes) {
    return 'Iqama for $prayer om $minutes minutter';
  }
}
