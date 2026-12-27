// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get appTitle => 'Islamilaiset tavat';

  @override
  String get navHome => 'Koti';

  @override
  String get navPrayerTimes => 'Rukousajat';

  @override
  String get navAllHabits => 'Kaikki tavat';

  @override
  String get navFivePrayers => 'Viisi rukousta';

  @override
  String get navAddHabit => 'Lisää uusi tapa';

  @override
  String get editHabitTitle => 'Muokkaa tapaa';

  @override
  String get editHabitAction => 'Muokkaa tapaa';

  @override
  String get settingsTitle => 'Asetukset';

  @override
  String get navAzkar => 'Muistelut';

  @override
  String get azkarReset => 'Aloita alusta';

  @override
  String get azkarMorning => 'Aamun muistelut';

  @override
  String get azkarEvening => 'Illan muistelut';

  @override
  String get azkarAfterPrayer => 'Rukouksen jälkeen';

  @override
  String get azkarSleep => 'Ennen nukkumaanmenoa';

  @override
  String get azkarWake => 'Herätessä';

  @override
  String get azkarAddHabit => 'Lisää päivittäiseksi tavaksi';

  @override
  String get azkarHabitAdded => 'Lisätty tapoihin';

  @override
  String reminderAfterPrayer(String prayer) {
    return '$prayer-rukouksen jälkeen';
  }

  @override
  String get settingsTheme => 'Teema';

  @override
  String get themeSystem => 'Järjestelmä';

  @override
  String get themeLight => 'Vaalea';

  @override
  String get themeDark => 'Tumma';

  @override
  String get settingsStartOfWeek => 'Viikon alkupäivä';

  @override
  String get settingsWidgetTransparency =>
      'Aloitusnäytön widgetin läpinäkyvyys';

  @override
  String get settingsPrayerTimeSettings => 'Rukousaika-asetukset';

  @override
  String get settingsPrayerTimeSettingsSubtitle =>
      'Sijainti, laskentamenetelmä ja rukousmuistutukset';

  @override
  String get settingsBackupRestore => 'Varmuuskopiointi ja palautus';

  @override
  String get settingsBackupRestoreSubtitle => 'Vie tai palauta tapatietosi';

  @override
  String get settingsLanguage => 'Kieli';

  @override
  String get settingsLanguageSystem => 'Puhelimen kieli';

  @override
  String get todayHabits => 'Tämän päivän tavat';

  @override
  String todayProgress(int completed, int total) {
    return 'Tänään: $completed / $total tapaa tehty';
  }

  @override
  String longestStreak(String daysText, String habitName) {
    return 'Pisin putki: $daysText · $habitName';
  }

  @override
  String get save => 'Tallenna';

  @override
  String get cancel => 'Peruuta';

  @override
  String get unsavedChangesTitle => 'Tallentamattomia muutoksia';

  @override
  String get unsavedChangesMessage =>
      'Rukousasetuksissasi on tallentamattomia muutoksia. Haluatko tallentaa ne ennen lähtemistä?';

  @override
  String get discardChanges => 'Hylkää';

  @override
  String get delete => 'Poista';

  @override
  String get edit => 'Muokkaa';

  @override
  String get archive => 'Arkistoi';

  @override
  String get unarchive => 'Palauta';

  @override
  String get archivedHabits => 'Arkistoidut tavat';

  @override
  String get noArchivedHabits => 'Ei arkistoituja tapoja';

  @override
  String get archivedHabitsHint =>
      'Arkistoidut tavat säilyttävät historiansa, mutta piilotetaan etusivulta ja tilastoista.';

  @override
  String get habitIcon => 'Kuvake';

  @override
  String get chooseIcon => 'Valitse kuvake';

  @override
  String get removeIcon => 'Poista kuvake';

  @override
  String get deleteHabitTitle => 'Poista tapa?';

  @override
  String deleteHabitMessage(String name) {
    return '\"$name\" ja sen koko historia poistetaan pysyvästi. Tätä ei voi kumota.';
  }

  @override
  String get habitDeleted => 'Tapa poistettu';

  @override
  String get habitArchived => 'Tapa arkistoitu';

  @override
  String get habitRestored => 'Tapa palautettu';

  @override
  String get setValue => 'Aseta';

  @override
  String get exportBackup => 'Vie varmuuskopio';

  @override
  String get restoreFromBackup => 'Palauta varmuuskopiosta';

  @override
  String get habitName => 'Tavan nimi';

  @override
  String get successMetric => 'Onnistumismittari';

  @override
  String get yesNo => 'Kyllä / Ei';

  @override
  String get number => 'Numero';

  @override
  String get streakTarget => 'Putkitavoite';

  @override
  String get targetStreakDays => 'Tavoiteputki (päivää)';

  @override
  String get schedule => 'Aikataulu';

  @override
  String get everyDay => 'Joka päivä';

  @override
  String get certainDaysOfWeek => 'Tietyt viikonpäivät';

  @override
  String get timesPerWeek => 'Tietty määrä kertoja viikossa';

  @override
  String get color => 'Väri';

  @override
  String get saveHabit => 'Tallenna tapa';

  @override
  String get habitFajrPrayer => 'Fajr-rukous';

  @override
  String get habitDhuhrPrayer => 'Dhuhr-rukous';

  @override
  String get habitAsrPrayer => 'Asr-rukous';

  @override
  String get habitMaghribPrayer => 'Maghrib-rukous';

  @override
  String get habitIshaPrayer => 'Isha-rukous';

  @override
  String get habitRecitingQuran => 'Koraanin lukeminen';

  @override
  String get todayLabel => 'Tänään';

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
  String get notifyMode => 'Ilmoita';

  @override
  String get silentMode => 'Äänetön';

  @override
  String get adhanMode => 'Adhan';

  @override
  String get weekdayMonday => 'Maanantai';

  @override
  String get weekdayTuesday => 'Tiistai';

  @override
  String get weekdayWednesday => 'Keskiviikko';

  @override
  String get weekdayThursday => 'Torstai';

  @override
  String get weekdayFriday => 'Perjantai';

  @override
  String get weekdaySaturday => 'Lauantai';

  @override
  String get weekdaySunday => 'Sunnuntai';

  @override
  String get settingsNumerals => 'Numeromuoto';

  @override
  String get numeralsWestern => 'Länsimaiset (0, 1, 2…)';

  @override
  String get numeralsEastern => 'Itäarabialaiset (٠, ١, ٢…)';

  @override
  String get unitPages => 'sivua';

  @override
  String get deleteEntryTitle => 'Poista merkintä';

  @override
  String get deleteEntryConfirm =>
      'Haluatko varmasti poistaa tämän merkinnän pysyvästi?';

  @override
  String get targetAmountLabel => 'Tavoitemäärä';

  @override
  String get unitLabel => 'Yksikkö';

  @override
  String get timesPerWeekLabel => 'Kertaa viikossa';

  @override
  String get restoreBackupTitle => 'Palauta varmuuskopio';

  @override
  String get restoreBackupConfirm =>
      'Tämä korvaa kaikki laitteelle tallennetut tavat valitun varmuuskopion tiedoilla. Jatketaanko?';

  @override
  String get restoreAction => 'Palauta';

  @override
  String get notificationPermissionDenied => 'Ilmoituslupaa ei myönnetty';

  @override
  String get prayerRemindersSubtitle =>
      'Pian jokaisen iqaman jälkeen kysytään, rukoilitko';

  @override
  String get reminderAfterIqama => 'Kysy iqaman jälkeen';

  @override
  String get azkarCountOnBeads => 'Laske helmillä';

  @override
  String get azkarAllAfterPrayer => 'Kaikki rukouksen jälkeiset adhkarit';

  @override
  String reminderMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get sendTestReminder => 'Lähetä testimuistutus nyt';

  @override
  String get batteryOptimizationHint =>
      'Jos muistutukset eivät silti saavu oikeaan aikaan, puhelimesi akun optimointi saattaa viivästyttää tai estää niitä taustalla.';

  @override
  String get batteryOptimizationButton =>
      'Vapauta tämä sovellus akun optimoinnista';

  @override
  String get exactAlarmButton => 'Salli tarkat hälytysajat (suositellaan)';

  @override
  String get exactAlarmGranted =>
      'Tarkat hälytykset ovat sallittuja — muistutukset saapuvat ajallaan.';

  @override
  String get exactAlarmNotGranted =>
      'Tarkat hälytykset eivät ole vieläkään sallittuja — kokeile juuri avautunutta järjestelmäasetusnäyttöä.';

  @override
  String get adhanTakbeerOnlyLabel => 'Vain takbir';

  @override
  String get adhanTakbeerOnlyHint =>
      'Pysäytä alkutakbirin jälkeen koko tallenteen toistamisen sijaan';

  @override
  String get adhanVoiceLabel => 'Adhan-ääni';

  @override
  String get adhanVoiceHint =>
      'Käytetään rukouksille, jotka on asetettu kaiutinkuvakkeeseen (adhan) rukousaikanäytöllä.';

  @override
  String get takbeerOnly => 'Vain takbir';

  @override
  String get fullAdhan => 'Täysi adhan';

  @override
  String get testAdhanVoice => 'Testaa tätä ääntä';

  @override
  String get adhanAudioMissing =>
      'Tälle äänelle ei vielä ole liitetty äänitiedostoa — lisää se kansioon android/app/src/main/res/raw kuullaksesi sen.';

  @override
  String get locationLabel => 'Sijainti';

  @override
  String get cityLabel => 'Kaupunki';

  @override
  String get latitudeLabel => 'Leveysaste';

  @override
  String get longitudeLabel => 'Pituusaste';

  @override
  String get citySearchHint => 'Hae kaupunkia';

  @override
  String get cityNotFoundPrompt => 'Etkö löydä kaupunkiasi?';

  @override
  String get pickOnMap => 'Valitse kartalta';

  @override
  String get noCitiesFound => 'Kaupunkeja ei löytynyt';

  @override
  String get mapPickerTitle => 'Valitse sijainti';

  @override
  String get mapPickerInstructions =>
      'Napauta karttaa mistä tahansa asettaaksesi rukousaikojen sijainnin';

  @override
  String get useThisLocation => 'Käytä tätä sijaintia';

  @override
  String get customLocationLabel => 'Mukautettu sijainti';

  @override
  String get calculationMethodLabel => 'Laskentamenetelmä';

  @override
  String get madhabLabel => 'Madhhab (Asr-laskenta)';

  @override
  String get shafiLabel => 'Shafi';

  @override
  String get hanafiLabel => 'Hanafi';

  @override
  String get manualCorrectionLabel => 'Manuaalinen korjaus (minuuttia)';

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
  String get cityLondon => 'Lontoo';

  @override
  String get cityNewYork => 'New York';

  @override
  String get cityCustom => 'Mukautettu';

  @override
  String get notificationPrayerTimeTitle => 'Rukousaika';

  @override
  String notificationPrayerTimeBody(String prayerName) {
    return 'On aika rukoilla $prayerName';
  }

  @override
  String get notificationReminderTitle => 'Rukousmuistutus';

  @override
  String notificationReminderBody(String prayerName) {
    return 'Rukoilitko $prayerName?';
  }

  @override
  String get notificationYes => 'Kyllä';

  @override
  String get notificationNo => 'Ei';

  @override
  String get weekdayMonShort => 'Ma';

  @override
  String get weekdayTueShort => 'Ti';

  @override
  String get weekdayWedShort => 'Ke';

  @override
  String get weekdayThuShort => 'To';

  @override
  String get weekdayFriShort => 'Pe';

  @override
  String get weekdaySatShort => 'La';

  @override
  String get weekdaySunShort => 'Su';

  @override
  String get pickAtLeastOneDay => 'Valitse vähintään yksi viikonpäivä';

  @override
  String get setValueTitle => 'Aseta arvo';

  @override
  String setUnitTitle(String unit) {
    return 'Aseta $unit';
  }

  @override
  String get metricCurrentStreak => 'Nykyinen putki';

  @override
  String get metricStreakTarget => 'Putkitavoite';

  @override
  String get metricMaximumStreak => 'Pisin putki';

  @override
  String get metricSuccessPercentage => 'Onnistumisprosentti';

  @override
  String get metricWeeklyAverage => 'Viikkokeskiarvo';

  @override
  String get metricMonthlyAverage => 'Kuukausikeskiarvo';

  @override
  String get backupDescription =>
      'Kaikki tapatiedot tallennetaan paikallisesti tähän laitteeseen. Vie varmuuskopiotiedosto säilyttääksesi kopion tai siirtääksesi sen toiselle laitteelle, esimerkiksi jakamalla se pilvipalveluun tai sähköpostiin.';

  @override
  String exportFailed(String error) {
    return 'Vienti epäonnistui: $error';
  }

  @override
  String importFailed(String error) {
    return 'Tuonti epäonnistui: $error';
  }

  @override
  String restoredCount(int count) {
    return 'Palautettiin $count tapaa';
  }

  @override
  String get shareBackupText => 'Islamilaiset tavat -varmuuskopio';

  @override
  String get valueAddedSuccess => 'Uusi arvo lisätty onnistuneesti';

  @override
  String get prayerSunrise => 'Auringonnousu';

  @override
  String get methodMuslimWorldLeague => 'Muslim World League';

  @override
  String get methodEgyptian => 'Egyptiläinen';

  @override
  String get methodKarachi => 'Karachi';

  @override
  String get methodUmmAlQura => 'Umm al-Qura';

  @override
  String get methodDubai => 'Dubai';

  @override
  String get methodMoonSightingCommittee => 'Kuun havainnointikomitea';

  @override
  String get methodNorthAmerica => 'Pohjois-Amerikka';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkey => 'Turkki';

  @override
  String get methodTehran => 'Teheran';

  @override
  String get methodOther => 'Muu';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count päivää',
      one: '$count päivä',
    );
    return '$_temp0';
  }

  @override
  String nextPrayerCountdownHm(int hours, int minutes) {
    return '$hours t $minutes min kuluttua';
  }

  @override
  String nextPrayerCountdownM(int minutes) {
    return '$minutes min kuluttua';
  }

  @override
  String get customColor => 'Mukautettu väri';

  @override
  String get selectColor => 'Valitse';

  @override
  String get navStatistics => 'Tilastot';

  @override
  String get reminderLabel => 'Muistutus';

  @override
  String get reminderEnabledLabel => 'Tapamuistutus';

  @override
  String get reminderEnabledSubtitle =>
      'Saat ilmoituksen tapasi valittuina päivinä valitsemanasi aikana';

  @override
  String get reminderTimeLabel => 'Muistutuksen aika';

  @override
  String get reminderIndependentHint =>
      'Tämä muistutus on erillinen rukousmuistutuksista ja toimii myös silloin, kun rukousmuistutukset ovat pois päältä.';

  @override
  String reminderDailyAt(String time) {
    return 'Klo $time';
  }

  @override
  String get reminderOff => 'Pois';

  @override
  String get notificationHabitReminderTitle => 'Tavan muistutus';

  @override
  String notificationHabitReminderBody(String habitName) {
    return 'On aika: $habitName';
  }

  @override
  String get enterName => 'Anna nimi';

  @override
  String get enterNumberGreaterThanZero =>
      'Anna numero, joka on suurempi kuin 0';

  @override
  String get enterNumberOneToSeven => 'Anna numero väliltä 1–7';

  @override
  String get onboardingSkip => 'Ohita';

  @override
  String get onboardingNext => 'Seuraava';

  @override
  String get onboardingGetStarted => 'Aloita';

  @override
  String get onboardingWelcomeTitle =>
      'Tervetuloa Islamic Habits -sovellukseen';

  @override
  String get onboardingWelcomeBody =>
      'Rakenna säännöllinen rutiini rukouksen, Koraanin ja sinulle tärkeiden tapojen ympärille.';

  @override
  String get onboardingHabitsTitle => 'Yksi napautus päivässä';

  @override
  String get onboardingHabitsBody =>
      'Seuraa kyllä/ei- ja numerotapoja, valitse omat värisi ja näe edistymisesi yhdellä silmäyksellä.';

  @override
  String get onboardingPrayerTitle => 'Rukousajat missä tahansa';

  @override
  String get onboardingPrayerBody =>
      'Valitse tuhansista kaupungeista tai valitse tarkka sijaintisi tarkkoja rukousaikoja varten.';

  @override
  String get onboardingRemindersTitle => 'Päivääsi sopivat muistutukset';

  @override
  String get onboardingRemindersBody =>
      'Aseta muistutus mille tahansa tavalle ja vastaa kyllä tai ei suoraan ilmoituksesta.';

  @override
  String get onboardingStatsTitle => 'Näe edistymisesi';

  @override
  String get onboardingStatsBody =>
      'Kaaviot, putket ja onnistumisprosentit auttavat sinua pysymään motivoituneena ja huomaamaan, mihin kannattaa keskittyä.';

  @override
  String get onboardingTasbeehTitle => 'Tasbeeh-laskuri';

  @override
  String get onboardingTasbeehBody =>
      'Pyyhkäise helmeä laskeaksesi dhikr-lauseesi, valitse valmis sarja ja mukauta helmeä väreillä ja kuvioilla.';

  @override
  String get statisticsOverallSuccess => 'Kokonaisonnistuminen';

  @override
  String get statisticsOverallSuccessSubtitle =>
      'Kaikkien kirjattujen tapapäivien osalta';

  @override
  String get statisticsBestStreak => 'Paras putki';

  @override
  String get statisticsTotalHabits => 'Tavat';

  @override
  String get statisticsDailyCompletion => 'Päivittäinen suoritus';

  @override
  String get statisticsDailyCompletionSubtitle =>
      'Tapojesi suoritus viimeisten 30 päivän ajalta';

  @override
  String get statisticsWeeklyProgress => 'Viikoittainen edistyminen';

  @override
  String get statisticsWeeklyProgressSubtitle =>
      'Keskimääräinen suoritus viimeisten neljän viikon ajalta';

  @override
  String get statisticsMonthlyProgress => 'Kuukausittainen edistyminen';

  @override
  String get statisticsMonthlyProgressSubtitle =>
      'Keskimääräinen suoritus viimeisten kuuden kuukauden ajalta';

  @override
  String get statisticsBreakdown => 'Tapojen erittely';

  @override
  String get statisticsBreakdownSubtitle =>
      'Suoritetut, väliin jääneet ja kirjaamattomat tapapäivät viimeisten 30 päivän ajalta';

  @override
  String get statisticsSuccess => 'Suoritettu';

  @override
  String get statisticsMissed => 'Väliin jäänyt';

  @override
  String get statisticsNoData => 'Ei tietoja';

  @override
  String get statisticsHabitPerformance => 'Tapojen suorituskyky';

  @override
  String get statisticsNoDataTitle => 'Ei vielä tietoja';

  @override
  String get statisticsNoDataBody =>
      'Aloita tapojesi kirjaaminen, niin näet täällä kaaviot, putket ja onnistumisprosentit.';

  @override
  String get navTasbeeh => 'Tasbih';

  @override
  String get tasbeehHint =>
      'Pyyhkäise mihin suuntaan tahansa — seuraava helmi nousee pimeästä';

  @override
  String get tasbeehReset => 'Nollaa';

  @override
  String get tasbeehGoalReached =>
      'Tavoite saavutettu — kunpa se hyväksyttäisiin';

  @override
  String get tasbeehKeepGoing => 'Jatka';

  @override
  String get tasbeehMix => 'Sekoitus';

  @override
  String get tasbeehChooseTitle => 'Valitse tasbih-tyyppi';

  @override
  String get tasbeehPresetAfterPrayerTitle => 'Rukouksen jälkeinen tasbih';

  @override
  String get tasbeehPresetGeneralTitle => 'Yleinen tasbih';

  @override
  String get tasbeehPresetSalawatTitle => 'Siunaus profeetalle ﷺ';

  @override
  String get tasbeehPresetBaqiyatTitle => 'Al-Baqiyat As-Salihat';

  @override
  String get tasbeehPresetIstighfarTitle => 'Istighfar';

  @override
  String get tasbeehPresetDuaYunusTitle => 'Yunuksen rukous ﷺ';

  @override
  String get tasbeehPresetKalimatanTitle => 'Kalimatan (kaksi sanaa)';

  @override
  String get tasbeehColors => 'Värit';

  @override
  String get tasbeehPatterns => 'Kuviot';

  @override
  String tasbeehUnlockAtStreak(int days) {
    return 'Avautuu $days päivän putkella';
  }

  @override
  String get tasbeehLockedHint =>
      'Lukitut kohteet avautuvat pisimmällä tottumusputkellasi.';

  @override
  String tasbeehDaysShort(int days) {
    return '$days pv';
  }

  @override
  String get reorderHabitsAction => 'Järjestä tavat uudelleen';

  @override
  String get reorderHabitsHint =>
      'Muuta järjestystä vetämällä tapaa kahvasta tai käyttämällä nuolia.';

  @override
  String get reorderDoneAction => 'Valmis';

  @override
  String get moveHabitUp => 'Siirrä ylös';

  @override
  String get moveHabitDown => 'Siirrä alas';

  @override
  String get autoPrayerSettingsLabel => 'Automaattiset asetukset';

  @override
  String get autoPrayerSettingsHint =>
      'Valitaan kaupunkisi maan mukaan. Poista käytöstä, jos haluat säätää itse.';

  @override
  String get iqamaLabel => 'Iqama';

  @override
  String get iqamaInLabel => 'Iqamaan';

  @override
  String get nextPrayerLabel => 'Seuraava rukous';

  @override
  String get channelPrayerReminders => 'Rukousmuistutukset';

  @override
  String get channelPrayerRemindersDescription =>
      'Kysyy, rukoilitko, jotta voit kirjata sen';

  @override
  String get channelAdhan => 'Adhan';

  @override
  String get channelAdhanDescription => 'Soittaa adhanin rukousaikana';

  @override
  String get channelHabitReminders => 'Tapamuistutukset';

  @override
  String get channelHabitRemindersDescription => 'Muistutukset tavoistasi';

  @override
  String get notificationsOffHint =>
      'Ilmoitukset on poistettu käytöstä, joten mitään ei tule perille.';

  @override
  String get turnOnNotifications => 'Ota käyttöön';

  @override
  String get habitFasting => 'Paasto';

  @override
  String get fastingDaysTitle => 'Paastopäivät';

  @override
  String get fastMonThu => 'Maanantai ja torstai';

  @override
  String get fastWhiteDays => 'Valkoiset päivät (13, 14, 15)';

  @override
  String get fastTasuaAshura => 'Tasu\'a ja Ashura';

  @override
  String get fastArafah => 'Arafan päivä';

  @override
  String get fastWhiteDay => 'Valkoinen päivä';

  @override
  String get fastTasua => 'Tasu\'a';

  @override
  String get fastAshura => 'Ashura';

  @override
  String get notificationFastingTitle => 'Huomenna on paastopäivä';

  @override
  String notificationFastingBody(String reason, String time) {
    return '$reason. Suhoor päättyy klo $time.';
  }

  @override
  String get settingsHijriAdjustment => 'Hijri-päivämäärän korjaus';

  @override
  String get navRamadan => 'Ramadan';

  @override
  String get ramadanDaysUntil => 'Päiviä ramadaniin';

  @override
  String get ramadanDay => 'Ramadanin päivä';

  @override
  String get habitTaraweeh => 'Tarawih-rukous';

  @override
  String get ramadanTaraweehHint => 'Joka ilta ramadanin aikana';

  @override
  String get ramadanKhatma => 'Koraanin luku loppuun';

  @override
  String get ramadanKhatmaHint =>
      'Nostaa Koraanin luvun tavoitetta ramadanin ajaksi';

  @override
  String get ramadanDailyGoal => 'Päivätavoite ramadanin aikana';

  @override
  String ramadanPagesPerDay(int pages) {
    return '$pages sivua päivässä';
  }

  @override
  String ramadanPagesRead(int read, int total) {
    return 'Luettu $read/$total sivua';
  }

  @override
  String ramadanPagesToFinish(int pages) {
    return '$pages sivua päivässä, niin ehdit loppuun';
  }

  @override
  String get ramadanPlanHint => 'Kaikki tässä päättyy id-juhlaan.';

  @override
  String get ramadanReminders => 'Muistutukset ennen ramadania';

  @override
  String get ramadanRemindersHint => 'Viikkoa ennen ja edellisenä iltana';

  @override
  String get notificationRamadanWeekTitle => 'Ramadaniin on viikko';

  @override
  String get notificationRamadanWeekBody => 'Avaa ja tee suunnitelmasi.';

  @override
  String get notificationRamadanEveTitle =>
      'Ramadanin odotetaan alkavan huomenna';

  @override
  String notificationRamadanEveBody(String time) {
    return 'Suhur päättyy klo $time.';
  }

  @override
  String get iqamaAfterAdhanTab => 'Iqama adhanin jälkeen';

  @override
  String get iqamaSoundOption => 'Ääni';

  @override
  String get iqamaVibrateOption => 'Värinä';

  @override
  String get iqamaSilentOption => 'Äänetön';

  @override
  String get iqamaTimesLabel => 'Iqama-ajat';

  @override
  String get askPrayedLabel => 'Kysy, rukoilitko';

  @override
  String minutesAfterIqama(String minutes) {
    return '$minutes min iqaman jälkeen';
  }

  @override
  String get differentPerPrayer => 'Eri jokaiselle rukoukselle';

  @override
  String get iqamaAlertLabel => 'Ennen iqamaa';

  @override
  String get notificationIqamaTitle => 'Iqama alkaa pian';

  @override
  String notificationIqamaBody(String prayer, int minutes) {
    return '$prayer: iqama $minutes minuutin kuluttua';
  }
}
