// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Kebiasaan Islami';

  @override
  String get navHome => 'Beranda';

  @override
  String get navPrayerTimes => 'Waktu salat';

  @override
  String get navAllHabits => 'Semua kebiasaan';

  @override
  String get navFivePrayers => 'Lima salat';

  @override
  String get navAddHabit => 'Tambah kebiasaan baru';

  @override
  String get editHabitTitle => 'Edit kebiasaan';

  @override
  String get editHabitAction => 'Edit kebiasaan';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get navAzkar => 'Dzikir';

  @override
  String get azkarReset => 'Mulai lagi';

  @override
  String get azkarMorning => 'Dzikir pagi';

  @override
  String get azkarEvening => 'Dzikir petang';

  @override
  String get azkarAfterPrayer => 'Setelah salat';

  @override
  String get azkarSleep => 'Sebelum tidur';

  @override
  String get azkarWake => 'Bangun tidur';

  @override
  String get azkarAddHabit => 'Jadikan kebiasaan harian';

  @override
  String get azkarHabitAdded => 'Ditambahkan ke kebiasaan';

  @override
  String reminderAfterPrayer(String prayer) {
    return 'Setelah $prayer';
  }

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsStartOfWeek => 'Awal minggu';

  @override
  String get settingsWidgetTransparency => 'Transparansi widget layar utama';

  @override
  String get settingsPrayerTimeSettings => 'Pengaturan waktu salat';

  @override
  String get settingsPrayerTimeSettingsSubtitle =>
      'Lokasi, metode perhitungan, dan pengingat salat';

  @override
  String get settingsBackupRestore => 'Cadangkan & Pulihkan';

  @override
  String get settingsBackupRestoreSubtitle =>
      'Ekspor atau pulihkan data kebiasaan Anda';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsLanguageSystem => 'Bahasa ponsel';

  @override
  String get todayHabits => 'Kebiasaan hari ini';

  @override
  String todayProgress(int completed, int total) {
    return 'Hari ini: $completed / $total kebiasaan selesai';
  }

  @override
  String longestStreak(String daysText, String habitName) {
    return 'Rentetan terpanjang: $daysText · $habitName';
  }

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get unsavedChangesTitle => 'Perubahan belum disimpan';

  @override
  String get unsavedChangesMessage =>
      'Pengaturan salat Anda memiliki perubahan yang belum disimpan. Simpan sebelum keluar?';

  @override
  String get discardChanges => 'Buang';

  @override
  String get delete => 'Hapus';

  @override
  String get edit => 'Edit';

  @override
  String get archive => 'Arsipkan';

  @override
  String get unarchive => 'Pulihkan';

  @override
  String get archivedHabits => 'Kebiasaan diarsipkan';

  @override
  String get noArchivedHabits => 'Tidak ada kebiasaan yang diarsipkan';

  @override
  String get archivedHabitsHint =>
      'Kebiasaan yang diarsipkan menyimpan riwayatnya tetapi disembunyikan dari Beranda dan statistik.';

  @override
  String get habitIcon => 'Ikon';

  @override
  String get chooseIcon => 'Pilih ikon';

  @override
  String get removeIcon => 'Hapus ikon';

  @override
  String get deleteHabitTitle => 'Hapus kebiasaan?';

  @override
  String deleteHabitMessage(String name) {
    return '\"$name\" dan seluruh riwayatnya akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get habitDeleted => 'Kebiasaan dihapus';

  @override
  String get habitArchived => 'Kebiasaan diarsipkan';

  @override
  String get habitRestored => 'Kebiasaan dipulihkan';

  @override
  String get setValue => 'Atur';

  @override
  String get exportBackup => 'Ekspor cadangan';

  @override
  String get restoreFromBackup => 'Pulihkan dari cadangan';

  @override
  String get habitName => 'Nama kebiasaan';

  @override
  String get successMetric => 'Ukuran keberhasilan';

  @override
  String get yesNo => 'Ya / Tidak';

  @override
  String get number => 'Angka';

  @override
  String get streakTarget => 'Target rentetan';

  @override
  String get targetStreakDays => 'Target rentetan (hari)';

  @override
  String get schedule => 'Jadwal';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String get certainDaysOfWeek => 'Hari tertentu dalam seminggu';

  @override
  String get timesPerWeek => 'Beberapa kali per minggu';

  @override
  String get color => 'Warna';

  @override
  String get saveHabit => 'Simpan kebiasaan';

  @override
  String get habitFajrPrayer => 'Salat Subuh';

  @override
  String get habitDhuhrPrayer => 'Salat Zuhur';

  @override
  String get habitAsrPrayer => 'Salat Asar';

  @override
  String get habitMaghribPrayer => 'Salat Magrib';

  @override
  String get habitIshaPrayer => 'Salat Isya';

  @override
  String get habitRecitingQuran => 'Membaca Al-Qur\'an';

  @override
  String get todayLabel => 'Hari ini';

  @override
  String get prayerFajr => 'Subuh';

  @override
  String get prayerDhuhr => 'Zuhur';

  @override
  String get prayerAsr => 'Asar';

  @override
  String get prayerMaghrib => 'Magrib';

  @override
  String get prayerIsha => 'Isya';

  @override
  String get notifyMode => 'Beri tahu';

  @override
  String get silentMode => 'Senyap';

  @override
  String get adhanMode => 'Azan';

  @override
  String get weekdayMonday => 'Senin';

  @override
  String get weekdayTuesday => 'Selasa';

  @override
  String get weekdayWednesday => 'Rabu';

  @override
  String get weekdayThursday => 'Kamis';

  @override
  String get weekdayFriday => 'Jumat';

  @override
  String get weekdaySaturday => 'Sabtu';

  @override
  String get weekdaySunday => 'Minggu';

  @override
  String get settingsNumerals => 'Angka';

  @override
  String get numeralsWestern => 'Barat (0, 1, 2…)';

  @override
  String get numeralsEastern => 'Arab Timur (٠, ١, ٢…)';

  @override
  String get unitPages => 'halaman';

  @override
  String get deleteEntryTitle => 'Hapus entri';

  @override
  String get deleteEntryConfirm =>
      'Apakah Anda yakin ingin menghapus entri ini secara permanen?';

  @override
  String get targetAmountLabel => 'Jumlah target';

  @override
  String get unitLabel => 'Satuan';

  @override
  String get timesPerWeekLabel => 'Kali per minggu';

  @override
  String get restoreBackupTitle => 'Pulihkan cadangan';

  @override
  String get restoreBackupConfirm =>
      'Tindakan ini akan mengganti semua kebiasaan yang tersimpan di perangkat ini dengan data dari cadangan yang dipilih. Lanjutkan?';

  @override
  String get restoreAction => 'Pulihkan';

  @override
  String get notificationPermissionDenied => 'Izin notifikasi tidak diberikan';

  @override
  String get prayerRemindersSubtitle =>
      'Tak lama setelah setiap iqamah, tanyakan apakah Anda sudah salat';

  @override
  String get reminderAfterIqama => 'Tanyakan setelah iqamah';

  @override
  String get azkarCountOnBeads => 'Hitung dengan tasbih';

  @override
  String get azkarAllAfterPrayer => 'Semua zikir setelah salat';

  @override
  String reminderMinutesShort(int count) {
    return '$count mnt';
  }

  @override
  String get sendTestReminder => 'Kirim pengingat uji coba sekarang';

  @override
  String get batteryOptimizationHint =>
      'Jika pengingat masih belum muncul tepat waktu, pengoptimalan baterai ponsel Anda mungkin menunda atau memblokirnya di latar belakang.';

  @override
  String get batteryOptimizationButton =>
      'Kecualikan aplikasi ini dari pengoptimalan baterai';

  @override
  String get exactAlarmButton => 'Izinkan waktu alarm tepat (disarankan)';

  @override
  String get exactAlarmGranted =>
      'Alarm tepat waktu diizinkan — pengingat akan muncul tepat waktu.';

  @override
  String get exactAlarmNotGranted =>
      'Alarm tepat waktu masih belum diizinkan — coba layar pengaturan sistem yang baru saja terbuka.';

  @override
  String get adhanTakbeerOnlyLabel => 'Hanya takbir';

  @override
  String get adhanTakbeerOnlyHint =>
      'Berhenti setelah takbir pembuka alih-alih memutar rekaman lengkap';

  @override
  String get adhanVoiceLabel => 'Suara azan';

  @override
  String get adhanVoiceHint =>
      'Digunakan untuk salat yang diatur ke ikon speaker (azan) di layar waktu salat.';

  @override
  String get takbeerOnly => 'Hanya takbir';

  @override
  String get fullAdhan => 'Azan lengkap';

  @override
  String get testAdhanVoice => 'Uji coba suara ini';

  @override
  String get adhanAudioMissing =>
      'Belum ada berkas audio untuk suara ini — tambahkan di android/app/src/main/res/raw untuk mendengarkannya.';

  @override
  String get locationLabel => 'Lokasi';

  @override
  String get cityLabel => 'Kota';

  @override
  String get latitudeLabel => 'Lintang';

  @override
  String get longitudeLabel => 'Bujur';

  @override
  String get citySearchHint => 'Cari kota';

  @override
  String get cityNotFoundPrompt => 'Tidak menemukan kota Anda?';

  @override
  String get pickOnMap => 'Pilih di peta';

  @override
  String get noCitiesFound => 'Tidak ada kota yang ditemukan';

  @override
  String get mapPickerTitle => 'Pilih lokasi';

  @override
  String get mapPickerInstructions =>
      'Ketuk di mana saja pada peta untuk mengatur lokasi waktu salat Anda';

  @override
  String get useThisLocation => 'Gunakan lokasi ini';

  @override
  String get customLocationLabel => 'Lokasi kustom';

  @override
  String get calculationMethodLabel => 'Metode perhitungan';

  @override
  String get madhabLabel => 'Mazhab (perhitungan Asar)';

  @override
  String get shafiLabel => 'Syafi\'i';

  @override
  String get hanafiLabel => 'Hanafi';

  @override
  String get manualCorrectionLabel => 'Koreksi manual (menit)';

  @override
  String get adjFajr => 'Subuh';

  @override
  String get adjDhuhr => 'Zuhur';

  @override
  String get adjAsr => 'Asar';

  @override
  String get adjMaghrib => 'Magrib';

  @override
  String get adjIsha => 'Isya';

  @override
  String get cityDoha => 'Doha';

  @override
  String get cityMecca => 'Mekah';

  @override
  String get cityMedina => 'Madinah';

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
  String get cityCustom => 'Kustom';

  @override
  String get notificationPrayerTimeTitle => 'Waktu salat';

  @override
  String notificationPrayerTimeBody(String prayerName) {
    return 'Sudah waktunya $prayerName';
  }

  @override
  String get notificationReminderTitle => 'Pengingat salat';

  @override
  String notificationReminderBody(String prayerName) {
    return 'Apakah Anda sudah melaksanakan $prayerName?';
  }

  @override
  String get notificationYes => 'Ya';

  @override
  String get notificationNo => 'Tidak';

  @override
  String get weekdayMonShort => 'Sen';

  @override
  String get weekdayTueShort => 'Sel';

  @override
  String get weekdayWedShort => 'Rab';

  @override
  String get weekdayThuShort => 'Kam';

  @override
  String get weekdayFriShort => 'Jum';

  @override
  String get weekdaySatShort => 'Sab';

  @override
  String get weekdaySunShort => 'Min';

  @override
  String get pickAtLeastOneDay => 'Pilih setidaknya satu hari dalam seminggu';

  @override
  String get setValueTitle => 'Atur nilai';

  @override
  String setUnitTitle(String unit) {
    return 'Atur $unit';
  }

  @override
  String get metricCurrentStreak => 'Rentetan Saat Ini';

  @override
  String get metricStreakTarget => 'Target Rentetan';

  @override
  String get metricMaximumStreak => 'Rentetan Terpanjang';

  @override
  String get metricSuccessPercentage => 'Persentase Keberhasilan';

  @override
  String get metricWeeklyAverage => 'Rata-rata Mingguan';

  @override
  String get metricMonthlyAverage => 'Rata-rata Bulanan';

  @override
  String get backupDescription =>
      'Semua data kebiasaan disimpan secara lokal di perangkat ini. Ekspor berkas cadangan untuk menyimpan salinan atau memindahkannya ke perangkat lain, misalnya dengan membagikannya ke penyimpanan cloud atau email.';

  @override
  String exportFailed(String error) {
    return 'Ekspor gagal: $error';
  }

  @override
  String importFailed(String error) {
    return 'Impor gagal: $error';
  }

  @override
  String restoredCount(int count) {
    return '$count kebiasaan dipulihkan';
  }

  @override
  String get shareBackupText => 'Cadangan Kebiasaan Islami';

  @override
  String get valueAddedSuccess => 'Nilai baru berhasil ditambahkan';

  @override
  String get prayerSunrise => 'Matahari terbit';

  @override
  String get methodMuslimWorldLeague => 'Liga Muslim Dunia';

  @override
  String get methodEgyptian => 'Mesir';

  @override
  String get methodKarachi => 'Karachi';

  @override
  String get methodUmmAlQura => 'Umm al-Qura';

  @override
  String get methodDubai => 'Dubai';

  @override
  String get methodMoonSightingCommittee => 'Komite Rukyatul Hilal';

  @override
  String get methodNorthAmerica => 'Amerika Utara';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapura';

  @override
  String get methodTurkey => 'Turki';

  @override
  String get methodTehran => 'Teheran';

  @override
  String get methodOther => 'Lainnya';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String nextPrayerCountdownHm(int hours, int minutes) {
    return 'dalam ${hours}j ${minutes}m';
  }

  @override
  String nextPrayerCountdownM(int minutes) {
    return 'dalam ${minutes}m';
  }

  @override
  String get customColor => 'Warna khusus';

  @override
  String get selectColor => 'Pilih';

  @override
  String get navStatistics => 'Statistik';

  @override
  String get reminderLabel => 'Pengingat';

  @override
  String get reminderEnabledLabel => 'Pengingat kebiasaan';

  @override
  String get reminderEnabledSubtitle =>
      'Dapatkan notifikasi pada hari-hari terjadwal kebiasaan ini di waktu yang Anda pilih';

  @override
  String get reminderTimeLabel => 'Waktu pengingat';

  @override
  String get reminderIndependentHint =>
      'Pengingat ini terpisah dari pengingat salat dan tetap berfungsi meskipun pengingat salat dimatikan.';

  @override
  String reminderDailyAt(String time) {
    return 'Pukul $time';
  }

  @override
  String get reminderOff => 'Mati';

  @override
  String get notificationHabitReminderTitle => 'Pengingat kebiasaan';

  @override
  String notificationHabitReminderBody(String habitName) {
    return 'Waktunya $habitName';
  }

  @override
  String get enterName => 'Masukkan nama';

  @override
  String get enterNumberGreaterThanZero => 'Masukkan angka lebih dari 0';

  @override
  String get enterNumberOneToSeven => 'Masukkan angka 1 sampai 7';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get onboardingNext => 'Berikutnya';

  @override
  String get onboardingGetStarted => 'Mulai';

  @override
  String get onboardingWelcomeTitle => 'Selamat datang di Islamic Habits';

  @override
  String get onboardingWelcomeBody =>
      'Bangun rutinitas yang konsisten seputar salat, Al-Qur\'an, dan kebiasaan yang penting bagi Anda.';

  @override
  String get onboardingHabitsTitle => 'Satu ketukan sehari';

  @override
  String get onboardingHabitsBody =>
      'Lacak kebiasaan Ya/Tidak dan angka, pilih warna Anda sendiri, dan lihat kemajuan Anda sekilas.';

  @override
  String get onboardingPrayerTitle => 'Waktu salat, di mana pun Anda berada';

  @override
  String get onboardingPrayerBody =>
      'Pilih dari ribuan kota atau pilih lokasi tepat Anda untuk waktu salat yang akurat.';

  @override
  String get onboardingRemindersTitle => 'Pengingat yang sesuai harimu';

  @override
  String get onboardingRemindersBody =>
      'Atur pengingat untuk kebiasaan apa pun dan jawab Ya atau Tidak langsung dari notifikasi.';

  @override
  String get onboardingStatsTitle => 'Lihat kemajuan Anda';

  @override
  String get onboardingStatsBody =>
      'Grafik, rentetan, dan tingkat keberhasilan membantu Anda tetap termotivasi dan mengetahui apa yang perlu diperhatikan.';

  @override
  String get onboardingTasbeehTitle => 'Penghitung Tasbih';

  @override
  String get onboardingTasbeehBody =>
      'Geser mutiara untuk menghitung zikir Anda, pilih rangkaian zikir, dan sesuaikan mutiara dengan warna serta pola.';

  @override
  String get statisticsOverallSuccess => 'Keberhasilan keseluruhan';

  @override
  String get statisticsOverallSuccessSubtitle =>
      'Di semua hari kebiasaan yang tercatat';

  @override
  String get statisticsBestStreak => 'Rentetan terbaik';

  @override
  String get statisticsTotalHabits => 'Kebiasaan';

  @override
  String get statisticsDailyCompletion => 'Penyelesaian harian';

  @override
  String get statisticsDailyCompletionSubtitle =>
      'Penyelesaian kebiasaan Anda selama 30 hari terakhir';

  @override
  String get statisticsWeeklyProgress => 'Kemajuan mingguan';

  @override
  String get statisticsWeeklyProgressSubtitle =>
      'Rata-rata penyelesaian selama empat minggu terakhir';

  @override
  String get statisticsMonthlyProgress => 'Kemajuan bulanan';

  @override
  String get statisticsMonthlyProgressSubtitle =>
      'Rata-rata penyelesaian selama enam bulan terakhir';

  @override
  String get statisticsBreakdown => 'Rincian kebiasaan';

  @override
  String get statisticsBreakdownSubtitle =>
      'Hari kebiasaan yang selesai, terlewat, dan belum dicatat dalam 30 hari terakhir';

  @override
  String get statisticsSuccess => 'Selesai';

  @override
  String get statisticsMissed => 'Terlewat';

  @override
  String get statisticsNoData => 'Tidak ada data';

  @override
  String get statisticsHabitPerformance => 'Performa kebiasaan';

  @override
  String get statisticsNoDataTitle => 'Belum ada data';

  @override
  String get statisticsNoDataBody =>
      'Mulai catat kebiasaan Anda untuk melihat grafik, rentetan, dan tingkat keberhasilan di sini.';

  @override
  String get navTasbeeh => 'Tasbih';

  @override
  String get tasbeehHint =>
      'Geser ke arah mana saja — manik berikutnya muncul dari kegelapan';

  @override
  String get tasbeehReset => 'Atur ulang';

  @override
  String get tasbeehGoalReached => 'Target tercapai — semoga diterima';

  @override
  String get tasbeehKeepGoing => 'Lanjutkan';

  @override
  String get tasbeehMix => 'Campuran';

  @override
  String get tasbeehChooseTitle => 'Pilih jenis tasbih';

  @override
  String get tasbeehPresetAfterPrayerTitle => 'Tasbih Setelah Salat';

  @override
  String get tasbeehPresetGeneralTitle => 'Tasbih Umum';

  @override
  String get tasbeehPresetSalawatTitle => 'Selawat Nabi ﷺ';

  @override
  String get tasbeehPresetBaqiyatTitle => 'Al-Baqiyat As-Salihat';

  @override
  String get tasbeehPresetIstighfarTitle => 'Istighfar';

  @override
  String get tasbeehPresetDuaYunusTitle => 'Doa Nabi Yunus ﷺ';

  @override
  String get tasbeehPresetKalimatanTitle => 'Kalimatan (Dua Kalimat)';

  @override
  String get tasbeehColors => 'Warna';

  @override
  String get tasbeehPatterns => 'Pola';

  @override
  String tasbeehUnlockAtStreak(int days) {
    return 'Terbuka dengan rentetan $days hari';
  }

  @override
  String get tasbeehLockedHint =>
      'Item terkunci terbuka dengan rentetan kebiasaan terpanjang Anda.';

  @override
  String tasbeehDaysShort(int days) {
    return '$days hr';
  }

  @override
  String get reorderHabitsAction => 'Ubah urutan kebiasaan';

  @override
  String get reorderHabitsHint =>
      'Seret kebiasaan dari gagangnya atau gunakan panah untuk mengubah urutannya.';

  @override
  String get reorderDoneAction => 'Selesai';

  @override
  String get moveHabitUp => 'Pindah ke atas';

  @override
  String get moveHabitDown => 'Pindah ke bawah';

  @override
  String get autoPrayerSettingsLabel => 'Pengaturan otomatis';

  @override
  String get autoPrayerSettingsHint =>
      'Dipilih sesuai negara kota Anda. Matikan untuk mengatur sendiri.';

  @override
  String get iqamaLabel => 'Iqamah';

  @override
  String get iqamaInLabel => 'Iqamah dalam';

  @override
  String get nextPrayerLabel => 'Salat berikutnya';

  @override
  String get channelPrayerReminders => 'Pengingat salat';

  @override
  String get channelPrayerRemindersDescription =>
      'Menanyakan apakah Anda sudah salat agar bisa dicatat';

  @override
  String get channelAdhan => 'Azan';

  @override
  String get channelAdhanDescription => 'Memutar azan saat waktu salat';

  @override
  String get channelHabitReminders => 'Pengingat kebiasaan';

  @override
  String get channelHabitRemindersDescription =>
      'Pengingat untuk kebiasaan Anda';

  @override
  String get notificationsOffHint =>
      'Notifikasi dimatikan, jadi tidak ada yang akan masuk.';

  @override
  String get turnOnNotifications => 'Aktifkan';

  @override
  String get habitFasting => 'Puasa';

  @override
  String get fastingDaysTitle => 'Hari puasa';

  @override
  String get fastMonThu => 'Senin dan Kamis';

  @override
  String get fastWhiteDays => 'Ayyamul Bidh (13, 14, 15)';

  @override
  String get fastTasuaAshura => 'Tasu\'a dan Asyura';

  @override
  String get fastArafah => 'Hari Arafah';

  @override
  String get fastWhiteDay => 'Ayyamul Bidh';

  @override
  String get fastTasua => 'Tasu\'a';

  @override
  String get fastAshura => 'Asyura';

  @override
  String get notificationFastingTitle => 'Besok hari puasa';

  @override
  String notificationFastingBody(String reason, String time) {
    return '$reason. Sahur berakhir pukul $time.';
  }

  @override
  String get settingsHijriAdjustment => 'Penyesuaian tanggal Hijriah';

  @override
  String get navRamadan => 'Ramadan';

  @override
  String get ramadanDaysUntil => 'Hari menuju Ramadan';

  @override
  String get ramadanDay => 'Hari Ramadan';

  @override
  String get habitTaraweeh => 'Tarawih';

  @override
  String get ramadanTaraweehHint => 'Setiap malam Ramadan';

  @override
  String get ramadanKhatma => 'Khatam Al-Quran';

  @override
  String get ramadanKhatmaHint =>
      'Menaikkan target kebiasaan membaca Al-Quran selama Ramadan';

  @override
  String get ramadanDailyGoal => 'Target harian di bulan Ramadan';

  @override
  String ramadanPagesPerDay(int pages) {
    return '$pages halaman per hari';
  }

  @override
  String ramadanPagesRead(int read, int total) {
    return '$read dari $total halaman dibaca';
  }

  @override
  String ramadanPagesToFinish(int pages) {
    return '$pages halaman per hari untuk khatam';
  }

  @override
  String get ramadanPlanHint => 'Semua di sini berakhir saat Idulfitri.';

  @override
  String get ramadanReminders => 'Pengingat sebelum Ramadan';

  @override
  String get ramadanRemindersHint => 'Seminggu sebelumnya dan malam sebelumnya';

  @override
  String get notificationRamadanWeekTitle => 'Ramadan tinggal seminggu lagi';

  @override
  String get notificationRamadanWeekBody => 'Buka untuk menyusun rencana Anda.';

  @override
  String get notificationRamadanEveTitle => 'Ramadan diperkirakan mulai besok';

  @override
  String notificationRamadanEveBody(String time) {
    return 'Sahur berakhir pukul $time.';
  }

  @override
  String get iqamaAfterAdhanTab => 'Iqamah setelah azan';

  @override
  String get iqamaSoundOption => 'Suara';

  @override
  String get iqamaVibrateOption => 'Getar';

  @override
  String get iqamaSilentOption => 'Senyap';

  @override
  String get iqamaTimesLabel => 'Waktu iqamah';

  @override
  String get askPrayedLabel => 'Tanya apakah sudah salat';

  @override
  String minutesAfterIqama(String minutes) {
    return '$minutes mnt setelah iqamah';
  }

  @override
  String get differentPerPrayer => 'Berbeda untuk tiap salat';

  @override
  String get iqamaAlertLabel => 'Sebelum iqamah';

  @override
  String get notificationIqamaTitle => 'Segera iqamah';

  @override
  String notificationIqamaBody(String prayer, int minutes) {
    return 'Iqamah $prayer dalam $minutes menit';
  }
}
